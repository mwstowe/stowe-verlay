# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# The Hugging Face commit the file is pinned to, so the checksum stays stable.
HF_COMMIT="5359861c739e955e79d9a303bcbc70fb988958b1"

DESCRIPTION="Multilingual Whisper base model (ggml format) for whisper.cpp"
HOMEPAGE="https://huggingface.co/ggerganov/whisper.cpp"
SRC_URI="https://huggingface.co/ggerganov/whisper.cpp/resolve/${HF_COMMIT}/ggml-base.bin -> ${P}.bin"
S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
RESTRICT="mirror"

src_unpack() {
	:
}

src_install() {
	insinto /usr/share/whisper.cpp/models
	newins "${DISTDIR}/${P}.bin" ggml-base.bin
}
