# Copyright 2026 Desider Project
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.87.0"
inherit cargo git-r3

DESCRIPTION="Desider desktop ecosystem shared library"
HOMEPAGE="https://github.com/playthe218/libdesider"
EGIT_REPO_URI="https://github.com/playthe218/libdesider.git"
EGIT_BRANCH="main"

LICENSE="LGPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0"
SLOT="0"
PROPERTIES="live"

DEPEND="
	gui-libs/gtk:4[wayland]
	sys-libs/pam
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

src_unpack() {
	git-r3_src_unpack
	cargo_live_src_unpack
}

src_install() {
	local src="${ED}/usr/src/desider/libdesider"
	dodir /usr/src/desider/libdesider
	cp -r Cargo.toml Cargo.lock build.rs src resources include tests \
		README.md WIDGETS.md LICENSE "${src}/" || die

	local so="libdesider.so" full="libdesider.so.0.3.0"

	newlib.so "$(cargo_target_dir)/${so}" "${full}"
	dosym "${full}" "/usr/$(get_libdir)/libdesider.so.0"
	dosym "${full}" "/usr/$(get_libdir)/${so}"

	doheader -r include/desider

	sed -e "s|^prefix=.*|prefix=${EPREFIX}/usr|" \
		-e "s|^libdir=.*|libdir=${EPREFIX}/usr/$(get_libdir)|" \
		resources/desider.pc > "${T}/desider.pc" || die
	insinto "/usr/$(get_libdir)/pkgconfig"
	doins "${T}/desider.pc"

	einstalldocs
}
