# Copyright 2026 Desider Project
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.87.0"
inherit cargo git-r3

DESCRIPTION="Minimal kiosk Wayland compositor for the Desider greeter"
HOMEPAGE="https://github.com/playthe218/desider-compositor"
EGIT_REPO_URI="https://github.com/playthe218/desider-compositor.git"
EGIT_BRANCH="main"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0"
SLOT="0"
PROPERTIES="live"

DEPEND="
	dev-libs/libinput
	media-libs/mesa
	sys-apps/systemd
	sys-auth/seatd
	x11-libs/libdrm
	x11-libs/libxkbcommon
	x11-libs/pixman
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

src_unpack() {
	git-r3_src_unpack
	cargo_live_src_unpack
}

src_install() {
	dobin "$(cargo_target_dir)/desider-compositor"
	einstalldocs
}
