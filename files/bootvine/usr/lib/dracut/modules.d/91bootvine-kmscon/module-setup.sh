#!/usr/bin/bash

# Run bootvine inside kmscon in the initramfs, which upstream only supports on NixOS.
# Same units as upstream's nix/nixos-module/phases/initrd.nix.

check() {
    require_binaries bootvine kmscon || return 1
    return 255
}

depends() {
    echo bootvine drm systemd-modules-load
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
    inst_simple "$moddir/bootvine-virtual-terminal.service" "$systemdsystemunitdir/bootvine-virtual-terminal.service"
    $SYSTEMCTL -q --root "$initdir" enable bootvine-virtual-terminal.service

    # Load the GPU driver before kmscon starts, or the screen goes black when it loads
    inst_simple "$moddir/gpu.conf" /usr/lib/modules-load.d/bootvine-gpu.conf
}
