# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )
DISTUTILS_USE_PEP517=hatchling
inherit distutils-r1 pypi

DESCRIPTION="Rip PGS and VobSub subtitles to SRT with OCR (tesseract)"
HOMEPAGE="https://github.com/ratoaq2/pgsrip https://pypi.org/project/pgsrip/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
RESTRICT="test"

# opencv-python on PyPI is media-libs/opencv[python] here; the optional RapidOCR
# engine (onnxruntime) is not packaged: tesseract is used.
RDEPEND="
	>=dev-python/appdirs-1.4.4[${PYTHON_USEDEP}]
	>=dev-python/babelfish-0.6.1[${PYTHON_USEDEP}]
	>=dev-python/cleanit-0.5.1[${PYTHON_USEDEP}]
	>=dev-python/click-8.5.0[${PYTHON_USEDEP}]
	>=dev-python/numpy-2.2[${PYTHON_USEDEP}]
	>=media-libs/opencv-4.12.0[python,${PYTHON_USEDEP}]
	>=dev-python/pysrt-1.1.2[${PYTHON_USEDEP}]
	>=dev-python/pytesseract-0.3.10[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-6.0[${PYTHON_USEDEP}]
	>=dev-python/trakit-0.2.3[${PYTHON_USEDEP}]
	app-text/tesseract
	media-video/mkvtoolnix
"

src_prepare() {
	distutils-r1_src_prepare
	# The PyPI name of OpenCV; Gentoo installs the same cv2 module as media-libs/opencv.
	sed -i -e "/opencv-python/d" pyproject.toml || die
}
