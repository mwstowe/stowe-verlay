# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )
DISTUTILS_USE_PEP517=hatchling
inherit distutils-r1 pypi

DESCRIPTION="Clean up subtitles: rules for OCR errors, tidying, SDH, styles"
HOMEPAGE="https://github.com/ratoaq2/cleanit https://pypi.org/project/cleanit/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
RESTRICT="test"

RDEPEND="
	>=dev-python/appdirs-1.4.4[${PYTHON_USEDEP}]
	>=dev-python/babelfish-0.6.1[${PYTHON_USEDEP}]
	>=dev-python/chardet-5.2.0[${PYTHON_USEDEP}]
	>=dev-python/click-8.2.1[${PYTHON_USEDEP}]
	>=dev-python/jsonschema-4.25.0[${PYTHON_USEDEP}]
	>=dev-python/pysrt-1.1.2[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-6.0.2[${PYTHON_USEDEP}]
"
