# Desider overlay

Gentoo overlay for testing Desider Desktop. Live (9999) ebuilds that build the `main` branches.
Requires systemd (the display manager does not support OpenRC).

```bash
emerge --ask app-eselect/eselect-repository dev-vcs/git
eselect repository add desider git https://github.com/desider-project/overlay.git
emaint sync -r desider
echo '*/*::desider **' > /etc/portage/package.accept_keywords/desider
emerge --ask x11-misc/desider-display-manager app-misc/desider-hello-world x11-terms/desider-terminal
```

C/C++ development files: `emerge dev-libs/libdesider`.

Rebuild after new commits (live packages do not update by version):

```bash
emerge --ask app-portage/smart-live-rebuild
smart-live-rebuild
```

Before enabling the display manager:

- Use a VM, or make sure you can get in over SSH.
- `desider-display-manager --test` runs without verifying or shutting anything down.
- Disable the current display manager, then `systemctl enable desider-display-manager.service`.
