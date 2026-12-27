#!/usr/bin/bash

# Run bootvine inside kmscon in the initramfs, which upstream only supports on NixOS.
# Based on upstream's nix/nixos-module/phases/initrd.nix.

check() {
    require_binaries bootvine kmscon || return 1
    return 255
}

depends() {
    echo bootvine drm
}

install() {
    local font_dir=/usr/share/fonts/nerd-fonts/JetBrainsMono

    inst_multiple kmscon systemctl \
        "$font_dir/JetBrainsMonoNerdFontMono-Regular.ttf" \
        "$font_dir/JetBrainsMonoNerdFontMono-Bold.ttf"
    # Loaded at runtime, so not found by dracut
    inst_libdir_file "kmscon/mod-freetype.so" "libfontconfig.so.1*"

    # Keyboard layouts, kmscon does not use the console keymap
    inst_multiple $(find -L /usr/share/xkeyboard-config-2 -type f)
    inst_symlink /usr/share/X11/xkb

    inst_simple "$moddir/fonts.conf" /etc/fonts/fonts.conf
    inst_simple "$moddir/kmscon.conf" "$systemdsystemunitdir/bootvine.service.d/10-kmscon.conf"
    inst_simple "$moddir/bootvine.toml" /etc/bootvine.toml
}
