-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function()
    hl.exec_cmd("$HOME/.config/hypr/scripts/wallpaper.sh")
    hl.exec_cmd("waybar")
    hl.exec_cmd("fcitx5 -d --replace")
    hl.exec_cmd("easyeffects --service-mode --hide-window")
    hl.exec_cmd("$HOME/.config/hypr/scripts/todo.sh")
end)
