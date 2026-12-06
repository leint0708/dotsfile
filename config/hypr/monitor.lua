------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/

-- Automatically configure every connected monitor at its highest resolution,
-- highest refresh rate for that resolution, and DPI-appropriate scale.
hl.monitor({
    output   = "",
    mode     = "highres",
    position = "auto",
    scale    = "auto",
})

-- Built-in 16" laptop panel at native 1.0x scale
-- Matched by description so it stays configured whether the connector is eDP-1 or eDP-2 across MUX modes
hl.monitor({
    output   = "desc:BOE NE160WUM-NXA",
    mode     = "highres",
    position = "0x0",
    scale    = 1,
})

-- External MSI MP251L E2 (HDMI 1.4b): 120Hz causes HDMI link hotplugs/flicker on this cable/monitor;
-- 100Hz is the highest rock-solid refresh rate on this link.
hl.monitor({
    output   = "desc:Microstep MSI MP251L E2 PD2M185100437",
    mode     = "1920x1080@100",
    position = "auto-right",
    scale    = 1,
})

-- Keep XWayland windows crisp under fractional scaling on other monitors
hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})
