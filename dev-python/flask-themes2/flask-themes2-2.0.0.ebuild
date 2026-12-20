# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )
DISTUTILS_USE_PEP517=flit
PYPI_PN="Flask-Themes2"

inherit distutils-r1 pypi

DESCRIPTION="Provides infrastructure for theming Flask applications"
HOMEPAGE="
	https://pypi.org/project/Flask-Themes2/
	https://github.com/sysr-q/flask-themes2
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~x86"
RESTRICT="mirror test"

RDEPEND="
	>=dev-python/flask-2.0[${PYTHON_USEDEP}]
"
