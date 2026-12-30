-- =============================================================================
-- ~/.config/hypr/configs/binds.lua
-- Hyprland 0.57.2 — Keybindings, Dispatchers Nativi e Clamshell Mode Ibrido
-- Hardware: MacBook Pro A1708 (tastiera Apple SPI + spi::kbd_backlight)
-- Ref: https://wiki.hypr.land/configuring/core/binds/
-- =============================================================================

local monitors  = require("configs.monitors")

local HOME      = os.getenv("HOME")
local LOCAL_BIN = HOME .. "/.local/bin"
local SCRIPTS   = HOME .. "/scripts"

-- ── Programmi e Modificatore Principale ──────────────────────────────────────
local mainMod     = "SUPER"
local terminal    = "kitty"
local fileManager = "nemo"
local vol_script  = LOCAL_BIN .. "/volume-wob.sh"

-- ── Terminali ────────────────────────────────────────────────────────────────
hl.bind(mainMod .. " + Return",                hl.dsp.exec_cmd(terminal .. " --title=fly-kitty"))
hl.bind(mainMod .. " + SHIFT + Return",        hl.dsp.exec_cmd(terminal .. " -o background=#A0D7F2 --title=fly-kitty-tiled"))
hl.bind(mainMod .. " + SHIFT + CTRL + Return", hl.dsp.exec_cmd(terminal .. " -o background=#000000 --title=fly-kitty"))
hl.bind(mainMod .. " + K",                     hl.dsp.exec_cmd(terminal))

-- ── Gestione Finestre ────────────────────────────────────────────────────────
hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + C",         hl.dsp.window.center())

-- SUPER + O: toggle floating con ridimensionamento (900x600) e centratura automatica
hl.bind(mainMod .. " + O", function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.timer(function()
        local win = hl.get_active_window()
        if win and win.floating then
            hl.dispatch(hl.dsp.window.resize({ x = 900, y = 600 }))
            hl.dispatch(hl.dsp.window.center())
        end
    end, { timeout = 50, type = "oneshot" })
end)

-- ── Applicazioni & Utility ───────────────────────────────────────────────────
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("pkill -x rofi || rofi -show drun"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("pkill -x rofi || cliphist list | rofi -dmenu -p 'Clipboard' | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("hyprshot -m output"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("firefox-developer-edition"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("pkill -SIGUSR1 -x waybar"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("apostrophe"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(SCRIPTS .. "/gammastep.sh toggle"))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd(SCRIPTS .. "/battery_tooltip.sh"))

-- ── Sistema & Alimentazione ──────────────────────────────────────────────────
-- Tasto di accensione: apre il power menu grafico Nord (richiede HandlePowerKey=ignore in logind)
hl.bind("XF86PowerOff",    hl.dsp.exec_cmd(SCRIPTS .. "/rofi-power.sh"))
hl.bind(mainMod .. " + R", hl.dsp.reload_config())
hl.bind(mainMod .. " + E", hl.dsp.exit())

-- ── Mouse Drag & Resize ──────────────────────────────────────────────────────
hl.bind(mainMod .. " + mouse:272",         hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + SHIFT + mouse:272", hl.dsp.window.drag(),   { mouse = true })

-- ── Navigazione Workspace (1–10; workspace 10 mappato sul tasto 0) ───────────
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Scroll workspace con rotellina del mouse
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- ── Audio (PipeWire / WirePlumber + OSD Wob) ─────────────────────────────────
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(vol_script .. " up"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(vol_script .. " down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(vol_script .. " mute"), { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

-- ── Luminosità Schermo & Retroilluminazione Tastiera ─────────────────────────
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"),  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"),  { locked = true, repeating = true })
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d 'spi::kbd_backlight' set 25%-"), { repeating = true })
hl.bind("XF86KbdBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -d 'spi::kbd_backlight' set +25%"), { repeating = true })

-- ── Coperchio Laptop (Clamshell Mode Ibrido con Monitor / TV Esterni) ────────
-- Chiusura: con monitor esterno disattiva eDP-1 (libera CRTC/iGPU); da solo usa DPMS off
hl.bind("switch:on:Lid Switch", function()
    if #hl.get_monitors() > 1 then
        hl.monitor({ output = "eDP-1", disabled = true })
    else
        hl.dispatch(hl.dsp.dpms({ action = "off", monitor = "eDP-1" }))
    end
    hl.exec_cmd("brightnessctl -d spi::kbd_backlight set 0%")
end, { locked = true })

-- Riapertura: riattiva eDP-1 via API Lua senza ricaricare l'intera config (preserva 10-bit P3)
hl.bind("switch:off:Lid Switch", function()
    local edp = hl.get_monitor("eDP-1")
    if not edp or not edp.enabled then
        monitors.enable_laptop()
    else
        hl.dispatch(hl.dsp.dpms({ action = "on", monitor = "eDP-1" }))
    end
    hl.exec_cmd("brightnessctl -d spi::kbd_backlight set 100%")
end, { locked = true })
