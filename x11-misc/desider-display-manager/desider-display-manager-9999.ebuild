# Copyright 2026 Desider Project
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.87.0"
inherit cargo git-r3 pam systemd toolchain-funcs

DESCRIPTION="Display manager and greeter for the Desider desktop"
HOMEPAGE="https://github.com/playthe218/desider-display-manager"
EGIT_REPO_URI="https://github.com/playthe218/desider-display-manager.git"
EGIT_BRANCH="main"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0"
SLOT="0"
PROPERTIES="live"

DEPEND="
	gui-libs/gtk:4[wayland]
	sys-libs/pam
"
RDEPEND="${DEPEND}
	acct-group/desider
	acct-user/desider
	dev-libs/libdesider-animation
	dev-libs/weston[drm,gles2,kiosk]
	media-fonts/noto-cjk
	media-libs/mesa
	sys-apps/dbus
	sys-apps/systemd[pam]
	x11-themes/adwaita-icon-theme
"
BDEPEND="virtual/pkgconfig"

src_unpack() {
	git-r3_src_unpack

	# Cargo.toml refers to libdesider by path (../libdesider)
	git-r3_fetch "https://github.com/playthe218/libdesider.git" refs/heads/main
	git-r3_checkout "https://github.com/playthe218/libdesider.git" "${WORKDIR}/libdesider"

	cargo_live_src_unpack
}

src_compile() {
	cargo_src_compile

	$(tc-getCC) ${CFLAGS} ${CPPFLAGS} ${LDFLAGS} -fPIC -shared -Wall -Wextra \
		-o "${T}/pam_desider_clear.so" pam/pam_desider_clear.c -lpam || die
}

src_install() {
	dobin "$(cargo_target_dir)/desider-display-manager"

	dopammod "${T}/pam_desider_clear.so"
	# The daemon checks the hardcoded path /usr/lib/security
	if [[ $(get_libdir) != lib ]]; then
		dosym -r "$(getpam_mod_dir)/pam_desider_clear.so" \
			/usr/lib/security/pam_desider_clear.so
	fi

	dopamd pam/desider-display-manager pam/desider-greeter \
		pam/desider-session pam/desider-session-x11

	insinto /etc/desider
	doins config/desider-display-manager.conf compositor/weston.ini

	systemd_dounit systemd/desider-display-manager.service

	insinto /usr/share/dbus-1/system.d
	doins dbus/*.conf

	# The greeter account and its home come from acct-user/desider,
	# so upstream's sysusers.d file is deliberately not installed.
	einstalldocs
}

pkg_postinst() {
	elog "Test in a VM or with a second way in (SSH) before relying on it."
	elog "Disable your current display manager, then run:"
	elog "  systemctl enable desider-display-manager.service"
}
