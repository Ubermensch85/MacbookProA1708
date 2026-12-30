-- =============================================================================
-- ~/.config/hypr/configs/monitors.lua
-- Hyprland 0.57.2 — Gestione Display, Color Management (Display P3) e Scaling
-- Hardware: MacBook Pro A1708 (Retina 13.3" 2560x1600 10-bit SDR Display P3)
-- Ref: https://wiki.hypr.land/configuring/core/monitors/
-- =============================================================================

local M = {}

-- Pannello interno Retina Display P3 10-bit (profilo EDID / wide color nativo)
M.laptop = {
    output              = "eDP-1",
    disabled            = false,
    mode                = "2560x1600@60",
    position            = "0x0",
    scale               = 1.6,
    bitdepth            = 10,
    cm                  = "edid",
    supports_wide_color = 1,
}

--- Riattiva il pannello interno con la configurazione canonica (clamshell mode).
function M.enable_laptop()
    hl.monitor(M.laptop)
end

-- Applicazione configurazione pannello interno
hl.monitor(M.laptop)

-- Uscita esterna USB-C / DisplayPort 4K (scala 2x per leggibilità HiDPI)
hl.monitor({
    output   = "DP-2",
    mode     = "3840x2160@60",
    position = "1600x0",
    scale    = 2.0,
})

-- Regola di fallback universale per qualsiasi altro display collegato
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

return M
