# Copyright 2026 Desider Project
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.87.0"
inherit cargo git-r3

DESCRIPTION="Optional animations for Desider"
HOMEPAGE="https://github.com/desider-project/libdesider-animation"
EGIT_REPO_URI="https://github.com/desider-project/libdesider-animation.git"
EGIT_BRANCH="main"

LICENSE="LGPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0"
SLOT="0"
PROPERTIES="live"

DEPEND="gui-libs/gtk:4"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

src_unpack() {
	git-r3_src_unpack
	cargo_live_src_unpack
}

src_install() {
	local src="${ED}/usr/src/desider/libdesider-animation"
	dodir /usr/src/desider/libdesider-animation
	cp -r Cargo.toml Cargo.lock src README.md LICENSE "${src}/" || die

	dolib.so "$(cargo_target_dir)/libdesider_animation.so"
	einstalldocs
}
