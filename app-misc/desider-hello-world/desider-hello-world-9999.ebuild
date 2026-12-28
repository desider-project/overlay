# Copyright 2026 Desider Project
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.87.0"
inherit cargo git-r3

DESCRIPTION="Desider window and popup demo"
HOMEPAGE="https://github.com/playthe218/desider-hello-world"
EGIT_REPO_URI="https://github.com/playthe218/desider-hello-world.git"
EGIT_BRANCH="main"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0"
SLOT="0"
PROPERTIES="live"
IUSE="+animation"

DEPEND="gui-libs/gtk:4[wayland]
	sys-libs/pam
"
RDEPEND="${DEPEND}
	animation? ( dev-libs/libdesider-animation )
"
BDEPEND="virtual/pkgconfig"

src_unpack() {
	git-r3_src_unpack

	# Cargo.toml refers to libdesider by path (../libdesider)
	git-r3_fetch "https://github.com/playthe218/libdesider.git" refs/heads/main
	git-r3_checkout "https://github.com/playthe218/libdesider.git" "${WORKDIR}/libdesider"

	cargo_live_src_unpack
}

src_install() {
	dobin "$(cargo_target_dir)/desider-hello-world"
	einstalldocs
}
