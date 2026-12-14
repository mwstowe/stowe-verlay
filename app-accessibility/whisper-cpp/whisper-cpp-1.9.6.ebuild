# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake toolchain-funcs

DESCRIPTION="Whisper speech recognition in C/C++ (the whisper-cli command)"
HOMEPAGE="https://github.com/ggml-org/whisper.cpp"
SRC_URI="https://github.com/ggml-org/whisper.cpp/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/whisper.cpp-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
# native: tune the bundled ggml for this CPU (-march=native). Without it ggml
# builds for a generic CPU and runs several times slower.
IUSE="+native openmp"
RESTRICT="mirror test"

# ggml is bundled and linked statically: whisper.cpp releases are tied to the
# ggml they ship, and nothing is installed that could clash with sci-ml/ggml.
# Only the whisper-cli binary is installed; models are separate packages
# (app-accessibility/whisper-cpp-model-base).

pkg_pretend() {
	use openmp && tc-check-openmp
}

pkg_setup() {
	use openmp && tc-check-openmp
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_SHARED_LIBS=OFF
		-DWHISPER_BUILD_TESTS=OFF
		-DWHISPER_BUILD_EXAMPLES=ON
		-DWHISPER_BUILD_SERVER=OFF
		-DWHISPER_SDL2=OFF
		-DWHISPER_CURL=OFF
		-DWHISPER_USE_SYSTEM_GGML=OFF
		-DGGML_NATIVE=$(usex native)
		-DGGML_OPENMP=$(usex openmp)
		-DGGML_CCACHE=OFF
	)
	cmake_src_configure
}

src_compile() {
	cmake_src_compile whisper-cli
}

src_install() {
	dobin "${BUILD_DIR}"/bin/whisper-cli
	einstalldocs
}
