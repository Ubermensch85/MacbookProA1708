-- =============================================================================
-- ~/.config/hypr/configs/input.lua
-- Hyprland 0.57.2 — Tastiera, Trackpad Force Touch e Gesture
-- Hardware: MacBook Pro A1708 (Tastiera IT Apple SPI, Trackpad Force Touch)
-- Ref: https://wiki.hypr.land/configuring/core/config-options/#input
-- =============================================================================

hl.config({
    input = {
        kb_layout    = "it",
        follow_mouse = 1,
        sensitivity  = -0.2,

        touchpad = {
            natural_scroll       = true,
            disable_while_typing = true,
            tap_to_click         = true,
        },
    },
})

-- Gesto nativo a 3 dita su trackpad (stile macOS) per cambiare workspace
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
