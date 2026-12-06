---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local vars = {
    terminal    = "kitty",
    fileManager = "kitty -e ranger",
    menu        = "pkill -x rofi || rofi -show drun",
    mainMod     = "SUPER", -- Sets "Windows" key as main modifier
}


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_SIZE", "20")

-- NVIDIA (Dedicated GPU mode)
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

-- Input Method (Fcitx5 + Bamboo for Vietnamese)
-- Omit GTK_IM_MODULE globally on Wayland so GTK uses native text-input-v3
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("QT_STYLE_OVERRIDE", "breeze")
hl.env("SDL_IM_MODULE", "fcitx")
hl.env("GLFW_IM_MODULE", "ibus")

return vars
