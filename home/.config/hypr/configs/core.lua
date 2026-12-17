-- =============================================================================
-- ~/.config/hypr/configs/core.lua
-- Hyprland 0.57.2 — Motore Compositor, Rendering, Cursore, Misc e Layout
-- Hardware: MacBook Pro A1708 (Intel i5-7360U / Iris Plus Graphics 640)
-- Ref: https://wiki.hypr.land/configuring/core/config-options/
--      https://wiki.hypr.land/configuring/layouts/dwindle-layout/
--      https://wiki.hypr.land/configuring/layouts/master-layout/
-- =============================================================================

hl.config({
    ecosystem = {
        no_donation_nag = true,
        no_update_news  = true,
    },

    render = {
        -- Direct scanout attivo (1): bypassa il compositing per finestre fullscreen
        direct_scanout = 1,
    },

    xwayland = {
        -- Evita la sfocatura delle app XWayland su display Retina con scaling 1.6x
        force_zero_scaling = true,
    },

    cursor = {
        -- Su Intel Iris Plus 640 (KMS/i915), i cursori hardware riducono il carico CPU
        no_hardware_cursors  = false,
        sync_gsettings_theme = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,

        -- Window swallowing per terminale Kitty (esclusi fly-kitty e noswallow)
        enable_swallow           = true,
        swallow_regex            = "^(kitty)$",
        swallow_exception_regex  = "^(fly-kitty|noswallow)$",

        -- Risveglio DPMS su movimento mouse o pressione tasti
        mouse_move_enables_dpms  = true,
        key_press_enables_dpms   = true,

        -- VRR disabilitato (pannello interno Apple Retina 60Hz fisso)
        vrr                      = 0,
    },

    -- Layout attivo: dwindle (impostato in appearance.lua -> general.layout)
    dwindle = {
        preserve_split         = true,
        split_width_multiplier = 1.5,
    },

    -- Configurazione pronta nel caso si passi al layout master
    master = {
        new_status = "slave",
        mfact      = 0.55,
    },
})
