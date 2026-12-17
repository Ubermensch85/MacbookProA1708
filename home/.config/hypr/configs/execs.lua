-- =============================================================================
-- ~/.config/hypr/configs/execs.lua
-- Hyprland 0.57.2 — Variabili d'Ambiente e Autostart di Sessione
-- Hardware: MacBook Pro A1708 (Intel Iris Plus 640 / Wayland / PipeWire)
-- Ref: https://wiki.hypr.land/configuring/core/environment-variables/
--      https://wiki.hypr.land/configuring/core/autostart/
-- =============================================================================

local HOME      = os.getenv("HOME")
local LOCAL_BIN = HOME .. "/.local/bin"
local SCRIPTS   = HOME .. "/scripts"

-- ── Variabili d'Ambiente (Wayland, VA-API, Toolkit e Cursore) ────────────────
local env_vars = {
    -- Identificazione sessione Wayland / XDG
    { "XDG_CURRENT_DESKTOP",          "Hyprland" },
    { "XDG_SESSION_TYPE",             "wayland" },
    { "XDG_SESSION_DESKTOP",          "Hyprland" },

    -- Accelerazione hardware Intel Kaby Lake (iHD) e browser/Electron nativi Wayland
    { "LIBVA_DRIVER_NAME",            "iHD" },
    { "MOZ_ENABLE_WAYLAND",           "1" },
    { "ELECTRON_OZONE_PLATFORM_HINT", "auto" },

    -- Backend grafici nativi Wayland con fallback X11/XCB
    { "GDK_BACKEND",                  "wayland,x11,*" },
    { "QT_QPA_PLATFORM",              "wayland;xcb" },
    { "QT_QPA_PLATFORMTHEME",         "qt6ct" },
    { "SDL_VIDEODRIVER",              "wayland" },
    { "CLUTTER_BACKEND",              "wayland" },

    -- Tema e dimensione cursore (coerenti con gsettings)
    { "HYPRCURSOR_THEME",             "Bibata-Original-Classic" },
    { "HYPRCURSOR_SIZE",              "24" },
    { "XCURSOR_THEME",                "Bibata-Original-Classic" },
    { "XCURSOR_SIZE",                 "24" },
}

for _, pair in ipairs(env_vars) do
    hl.env(pair[1], pair[2])
end

-- ── Autostart Sessione (eseguito una sola volta all'avvio di Hyprland) ───────
-- Nota: polkit è gestito da hyprpolkitagent.service (systemd --user)
hl.on("hyprland.start", function()
    -- Esporta le variabili di sessione verso DBus e systemd --user
    -- (--systemd sostituisce la chiamata ridondante a systemctl import-environment)
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")

    -- Notifiche Wayland, retroilluminazione tastiera SPI, automount e clipboard
    hl.exec_cmd("mako")
    hl.exec_cmd("/usr/local/bin/kbd-backlight.sh")
    hl.exec_cmd("udiskie --no-tray")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- OSD Overlay (Wob) per volume e luminosità tramite FIFO
    hl.exec_cmd("rm -f $XDG_RUNTIME_DIR/wob.wob && mkfifo $XDG_RUNTIME_DIR/wob.wob && tail -f $XDG_RUNTIME_DIR/wob.wob | wob")
    hl.exec_cmd(LOCAL_BIN .. "/brightness-monitor.sh")

    -- Preferenze GTK / GNOME / Cinnamon (un unico processo shell all'avvio)
    hl.exec_cmd(table.concat({
        "gsettings set org.gnome.desktop.interface gtk-theme Adwaita",
        "gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'",
        "gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Original-Classic'",
        "gsettings set org.gnome.desktop.interface cursor-size 24",
        "gsettings set org.gnome.desktop.interface font-name 'JetBrains Mono 11'",
        "gsettings set org.gnome.desktop.interface text-scaling-factor 1.0",
        "gsettings set org.cinnamon.desktop.default-applications.terminal exec kitty",
    }, " && "))

    -- Display-dipendenti: attende l'inizializzazione dei monitor (ICC/EDID gestito in monitors.lua)
    hl.timer(function()
        hl.exec_cmd("swaybg -i " .. HOME .. "/Immagini/mareverticale-1080p.jpg -m fill")
    end, { timeout = 500, type = "oneshot" })

    hl.timer(function()
        hl.exec_cmd("sh " .. SCRIPTS .. "/waybar.sh")
    end, { timeout = 800, type = "oneshot" })
end)
