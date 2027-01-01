# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )

inherit python-single-r1 systemd

DESCRIPTION="Automatic video library manager for TV shows (pymedusa)"
HOMEPAGE="https://github.com/pymedusa/Medusa"
SRC_URI="https://github.com/pymedusa/Medusa/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/Medusa-${PV}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="mirror test"

# Upstream vendors its Python dependencies in lib/ and ext/.
RDEPEND="
	${PYTHON_DEPS}
	acct-user/medusa
	acct-group/medusa
	media-libs/libmediainfo
"

# Local changes, see files/${PV}/:
#  0001  Recommended Shows: English titles (AniDB dump, AniList), per-source
#        lazy loading, ?subcat= filter, batched externals/library lookups,
#        name-based "already in library" matching. Touches the .vue sources.
#  0002  Do not re-search torrent-snatched episodes for 48 hours.
#  0003  ShanaProject: parse the site's new markup (all rows failed with
#        "Failed parsing provider"), including MiB/GiB sizes and Django-style dates.
#  0004  Post-processing refusals because the library already has an equal or
#        better file ("File exists. Marking it unsafe to replace") are no longer
#        handled as failed downloads. Otherwise every such file marks the library
#        episode as failed/wanted and starts a new search, every processing run.
#  0005  Post-processing: when a release name has no season ("Show - 12") and was
#        snatched for a specific episode, use that episode instead of the one the
#        name parses to. Otherwise a season 4 file lands on, and replaces, 1x12.
#  0006  adba (AniDB) wrote ED2KCache.pickle and Session.cfg next to the program;
#        the install is read-only, so use the working directory (the data dir).
#  0007  Subtitles: subliminal saves .ass/.ssa/.vtt subtitles with their own
#        extension, but Medusa looked for ".srt" and failed with FileNotFoundError.
#  0008  Files that cannot be matched to an episode (NCOP/NCED extras in a season
#        pack) are no longer handled as failed downloads. The pack folder name was
#        parsed as the whole season, which then was marked failed and searched again.
#  0009  IMDb: IMDb stopped issuing the temporary credentials the bundled IMDbPie 5.8.1 needs
#        (api.imdbws.com 403), so adding shows, show updates and the IMDb recommendations
#        failed. Uses the GraphQL based IMDbPie 5.8.4 (MIT, not yet in upstream Medusa:
#        pymedusa/Medusa#12548) and adjusts the IMDb indexer to its episode data. The
#        Medusa specific iter_title_names() helper is kept. Drop when Medusa bundles it.
#  0010  Indexer sessions (TVDB, TMDB, TVmaze) log why they could not connect, as a warning.
#        Before, only "Missing response" was shown and the reason was a debug message.
#  0011  0004/0008 also for the download handler (single resource): skipped files do not
#        start failed download handling there either.
#  0012  A failed download only searches for its own episodes again: the retry is a
#        backlog search, not a forced one (which took Ignored, Skipped and Archived
#        episodes); results for another show than the one searched are dropped; a failed
#        season pack fails the episodes it was snatched for, not the whole season, and an
#        episode that was never snatched keeps its Ignored/Skipped/Archived status.
#  0013  AniDB (adba): a failed command no longer holds adba's lock forever, which hung every
#        later AniDB call (post-processing with "add to MyList", anime searches). Replies are
#        waited for with a timeout, a late reply is dropped instead of killing the link
#        thread, and a command that gets no reply or hits a socket error is tried again
#        (3 tries, 5 s then 10 s apart), on a new link if the old one died. Not when banned.
# The patched .vue files are compiled into themes/*/assets/js/medusa-runtime.js,
# which is shipped prebuilt (built with webpack from the patched v${PV} tree).
PATCHES=(
	"${FILESDIR}/${PV}/0001-recommended-shows-english-titles-lazy-load-library-match.patch"
	"${FILESDIR}/${PV}/0002-skip-research-of-torrent-snatched-episodes-48h.patch"
	"${FILESDIR}/${PV}/0003-shanaproject-new-site-layout.patch"
	"${FILESDIR}/${PV}/0004-dont-fail-episodes-for-not-an-upgrade-files.patch"
	"${FILESDIR}/${PV}/0005-use-snatched-episode-when-release-name-has-no-season.patch"
	"${FILESDIR}/${PV}/0006-adba-cache-files-in-working-directory.patch"
	"${FILESDIR}/${PV}/0007-subtitle-path-uses-subtitle-format-extension.patch"
	"${FILESDIR}/${PV}/0008-dont-fail-seasons-for-unidentifiable-files.patch"
	"${FILESDIR}/${PV}/0009-imdb-use-graphql-imdbpie-5.8.4.patch"
	"${FILESDIR}/${PV}/0010-indexer-session-warn-connection-errors.patch"
	"${FILESDIR}/${PV}/0011-failed-download-flag-for-single-resource.patch"
	"${FILESDIR}/${PV}/0012-failed-download-search-only-the-failed-episodes.patch"
	"${FILESDIR}/${PV}/0013-adba-release-lock-on-errors-retry-with-backoff.patch"
)

src_prepare() {
	default
	# Replace the compiled frontend bundle with the one built from patched sources.
	tar -xJf "${FILESDIR}/${PV}/${P}-themes-recommended.tar.xz" -C "${S}" || die
	# The shipped source map no longer matches the replaced bundle.
	rm -f "${S}"/themes/*/assets/js/medusa-runtime.js.map || die
}

src_install() {
	# Frontend sources, tests and API docs tooling are not needed at runtime.
	rm -r themes-default tests dredd || die
	rm -rf .git* .editorconfig || die

	insinto /usr/share/medusa
	doins -r .
	fperms 0755 /usr/share/medusa/start.py

	python_optimize "${ED}/usr/share/medusa"

	cat > "${T}/medusa" <<-EOF || die
		#!/bin/sh
		exec ${PYTHON} /usr/share/medusa/start.py "\$@"
	EOF
	dobin "${T}/medusa"

	newinitd "${FILESDIR}/medusa.initd" medusa
	newconfd "${FILESDIR}/medusa.confd" medusa
	systemd_dounit "${FILESDIR}/medusa.service"
}

pkg_postinst() {
	# Created here (not installed) so upgrades never change the ownership of
	# an existing data directory, e.g. one used by a different service user.
	if [[ ! -e ${EROOT}/var/lib/medusa ]]; then
		install -d -m 0750 -o medusa -g medusa "${EROOT}/var/lib/medusa" || die
	fi

	elog "Medusa data (config.ini, *.db, cache, Logs) lives in /var/lib/medusa."
	elog "Override with MEDUSA_DATADIR in /etc/conf.d/medusa, or edit the unit."
	elog "Start with: rc-service medusa start  (or systemctl start medusa)"
	elog "Web UI: http://localhost:8081 by default."
	elog ""
	elog "The code tree is read-only package-managed: do not use the in-app"
	elog "updater, upgrade through the package manager instead."
}
