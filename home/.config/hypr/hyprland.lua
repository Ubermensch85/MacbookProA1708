-- =============================================================================
-- ~/.config/hypr/hyprland.lua
-- Hyprland 0.57.2 — Configurazione Modulare Lua
-- Hardware: MacBook Pro A1708 (Intel i5-7360U / Iris Plus Graphics 640 / Retina P3)
-- Documentazione ufficiale: https://wiki.hypr.land/configuring/
-- =============================================================================
--
-- Architettura dei moduli (ordine coerente con il ciclo di vita ufficiale):
--   1. configs.execs       — Variabili d'ambiente Wayland e autostart sessione
--   2. configs.monitors    — Display Retina 10-bit P3, DP-2 e helper clamshell
--   3. configs.core        — Motore compositor, rendering, cursor, misc, layout
--   4. configs.appearance  — Tema Nord + Electric Blue, bordi, blur, animazioni
--   5. configs.input       — Tastiera IT, trackpad Force Touch e gesture 3 dita
--   6. configs.binds       — Keybindings, dispatchers nativi e clamshell ibrido
--   7. configs.rules       — Window rules e layer rules (con nomi espliciti)
-- =============================================================================

require("configs.execs")
require("configs.monitors")
require("configs.core")
require("configs.appearance")
require("configs.input")
require("configs.binds")
require("configs.rules")
