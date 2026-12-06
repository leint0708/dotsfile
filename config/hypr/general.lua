-----------------------
---- LOOK AND FEEL ----
-----------------------

local theme                 = require("theme")
local active_border_color   = theme.active_border_color
local inactive_border_color = theme.inactive_border_color

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 1,

        col = {
            active_border   = active_border_color,
            inactive_border = inactive_border_color,
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",

        snap = {
            enabled        = true,
            window_gap     = 10,
            monitor_gap    = 10,
            border_overlap = false,
            respect_gaps   = true,
        },
    },

    decoration = {
        rounding           = 0,
        active_opacity     = 1.0,
        inactive_opacity   = 1.0,
        fullscreen_opacity = 1.0,

        dim_inactive = false,
        dim_modal    = false,
        dim_special  = 0.0,
        dim_around   = 0.0,

        shadow = {
            enabled = false,
        },

        blur = {
            enabled = false,
        },

        glow = {
            enabled = false,
        },

        motion_blur = {
            enabled = false,
        },

        wobble = {
            enabled = false,
        },
    },

    animations = {
        enabled = true,
    },
})
