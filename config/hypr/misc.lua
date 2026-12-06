----------------
----  MISC  ----
----------------

local theme = require("theme")

hl.config({
    misc = {
        force_default_wallpaper    = 0,
        disable_hyprland_logo      = true,
        disable_splash_rendering   = true,
        background_color           = theme.hypr_bg,
        font_family                = "GeistMono Nerd Font",
        focus_on_activate          = false,
        vrr                        = 0,
        mouse_move_enables_dpms    = true,
        key_press_enables_dpms     = true,
        middle_click_paste         = false,
        allow_session_lock_restore = true,
        anr_missed_pings           = 3,
        on_focus_under_fullscreen  = 1,
        disable_scale_notification = true,
        animate_manual_resizes     = true,
        float_force_onscreen       = true,
        new_float_force_onscreen   = true,
    },

    -- Disable hardware cursors on NVIDIA to prevent disappearing/flickering cursor
    cursor = {
        no_hardware_cursors = true,
    },
})


----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})

-- Disable layer animations on rofi to prevent startup/redraw layer glitches
hl.layer_rule({
    name    = "no-anim-rofi",
    match   = { namespace = "^rofi" },
    no_anim = true,
})


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

local suppressMaximizeRule = hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name  = "float-dialogs",
    match = {
        class = "^(org\\.pulseaudio\\.pavucontrol|blueman-manager|nm-connection-editor|xdg-desktop-portal-gtk|polkit-gnome-authentication-agent-1)$",
    },

    float  = true,
    center = true,
})

hl.window_rule({
    name  = "float-picture-in-picture",
    match = { title = "^(Picture-in-Picture)$" },

    float = true,
    pin   = true,
})
