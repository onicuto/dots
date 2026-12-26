-- Programs and autostart definitions (migrated from programs.conf)

local P = {
    terminal    = "ghostty",
    fileManager = "thunar",
    menu        = "wofi --show drun --width 500 --height 500",
    music       = "~/.config/hypr/scripts/apple-music",
    telegram    = "Telegram",
    browser     = "zen-browser",
    reflector   = "sudo reflector --sort rate --save /etc/pacman.d/mirrorlist --country Russia --latest 50",
    cava_cmd    = "ghostty -e cava",
    cava_rules  = { workspace = 3, float = true, size = "940 326", move = "6 748" },
    fastfetch   = "/usr/bin/fastfetch",
}

hl.on("hyprland.start", function()
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hyprlock")
    hl.exec_cmd(P.telegram)
    hl.exec_cmd(P.music)
    hl.exec_cmd(P.browser)
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd(P.cava_cmd, P.cava_rules)
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("hyprctl setcursor MacOS-Tahoe-Cursor 16")
    hl.exec_cmd("/usr/lib/xdg-desktop-portal-hyprland")
    hl.exec_cmd("pulsesync")
    hl.exec_cmd("amixer -c Microphone set Mic playback mute")
end)

return P
