-- =============================================================================
-- ~/.config/hypr/configs/rules.lua
-- Hyprland 0.57.2 — Window Rules e Layer Rules (MacBook Pro A1708)
-- Ref: https://wiki.hypr.land/configuring/core/rules/
--
-- Effetti statici (valutati all'apertura):
--   float, tile, fullscreen, maximize, move, size, center, pseudo,
--   monitor, workspace, pin, no_initial_focus, suppress_event
-- Effetti dinamici (rivalutati al cambio di stato/proprietà):
--   opacity, border_color, border_size, rounding, no_blur, no_shadow,
--   no_focus, idle_inhibit, render_unfocused, no_shortcuts_inhibit, ...
-- =============================================================================

local OPAQUE        = "1.0 override 1.0 override"
local GEFORCE_CLASS = "^([Gg]e[Ff]orce.*|geforcenow-electron)$"

--- Helper idiomatico Lua per finestre floating + centrate.
---@param name string
---@param match table<string, string|number|boolean>
---@param extra? table<string, any>
local function float_centered(name, match, extra)
    local spec = {
        name   = name,
        match  = match,
        float  = true,
        center = true,
    }
    if extra then
        for k, v in pairs(extra) do
            spec[k] = v
        end
    end
    return hl.window_rule(spec)
end

-- ════════════════════════════════════════════════════════════════════════════
-- REGOLE GLOBALI (Comportamento Base & Compatibilità XWayland)
-- ════════════════════════════════════════════════════════════════════════════

-- Ignora richieste arbitrarie di massimizzazione (app Electron, browser, ecc.)
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix drag & drop su XWayland (regola ufficiale Hyprland)
hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- ════════════════════════════════════════════════════════════════════════════
-- DIALOG E FINESTRE MODALI
-- ════════════════════════════════════════════════════════════════════════════

-- Qualsiasi finestra riconosciuta nativamente come modale (Wayland/XWayland)
float_centered("modal-windows", { modal = true })

-- Fallback per dialog che non dichiarano il flag modal (app legacy / XWayland)
float_centered("dialog-titles", {
    title = "^(Open File|Open Folder|Save As|Save File|Salva come|Apri|Preferences|Settings|Impostazioni|Print|Stampa|Alert|Confirm|Error|Warning|About|Find|Search).*$",
})

-- Dialog specifici di Firefox Developer Edition
float_centered("firefox-dialogs", {
    class = "^firefox-developer-edition$",
    title = "^(Opening|Save|Salva|Enter name|Alert|Confirm|Print|About Mozilla).*$",
})

-- Finestre secondarie / sessioni di AnyDesk
float_centered("anydesk-secondary", {
    class = "^([Aa]nydesk)$",
    title = "negative:^(AnyDesk)$",
})

-- ════════════════════════════════════════════════════════════════════════════
-- SISTEMA E UTILITY FLOATING
-- ════════════════════════════════════════════════════════════════════════════

float_centered("polkit-agent",          { class = "^(hyprpolkitagent|org\\.hyprland\\.hyprpolkitagent)$" })
float_centered("pavucontrol",           { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol)$" }, { size = { 820, 560 } })
float_centered("fly-foot-write-init",   { initial_title = "^(fly-foot-write)$" },  { size = { 858, 534 } })
float_centered("fly-foot-write",        { title = "^(fly-foot-write)$" },          { size = { 858, 534 } })
float_centered("fly-kitty-init",        { initial_title = "^(fly-kitty)$" },       { size = { 900, 600 } })
float_centered("fly-kitty",             { title = "^(fly-kitty)$" },               { size = { 900, 600 } })
float_centered("fly-foot-tiled-init",   { initial_title = "^(fly-foot-tiled)$" },  { size = { 900, 600 } })
float_centered("fly-foot-tiled",        { title = "^(fly-foot-tiled)$" },          { size = { 900, 600 } })
float_centered("fly-foot-info-class",   { class = "^(fly-foot-info)$" },           { size = { 858, 534 } })
float_centered("fly-kitty-info",        { class = "^(fly-kitty-info)$" },          { size = { 660, 360 } })

-- fly-foot-info (foot pinned in alto a destra)
hl.window_rule({
    name  = "fly-foot-info-pinned",
    match = { initial_class = "^(foot)$", initial_title = "^(fly-foot-info)$" },
    float = true,
    pin   = true,
    size  = { 900, 600 },
    move  = { "45%", "8%" },
})

-- Kitty posizionato su workspace 2
hl.window_rule({
    name  = "kitty-ws2",
    match = { class = "^(kitty)$", workspace = "2" },
    float = true,
    size  = { 700, 450 },
    move  = { 864, 80 },
})

-- ════════════════════════════════════════════════════════════════════════════
-- APPLICAZIONI SPECIFICHE & MEDIA (100% opache)
-- ════════════════════════════════════════════════════════════════════════════

-- Forza opacità piena (1.0) per browser, player video e visualizzatori documenti
hl.window_rule({
    name    = "opaque-apps",
    match   = { class = "^(firefox-developer-edition|firefox|librewolf|chromium|brave-browser|mpv|haruna|[Aa]tril)$" },
    opacity = OPAQUE,
})

-- Apostrophe (Editor Markdown: opaco e senza blur)
hl.window_rule({
    name    = "apostrophe",
    match   = { class = "^(org\\.gnome\\.gitlab\\.somas\\.Apostrophe)$" },
    opacity = OPAQUE,
    no_blur = true,
})

-- Dirette Streaming (MPV floating PIP in alto a destra: Sky TG24, Telemia, Bugalalla)
hl.window_rule({
    name      = "mpv-pip",
    match     = { class = "^(mpv-pip)$" },
    float     = true,
    size      = { 480, 270 },
    move      = { 1100, 48 },
    opacity   = OPAQUE,
    no_blur   = true,
    no_shadow = true,
})

-- AnyDesk (base comune + finestra principale floating)
hl.window_rule({
    name                 = "anydesk-base",
    match                = { class = "^([Aa]nydesk)$" },
    opacity              = OPAQUE,
    no_shortcuts_inhibit = true,
})

float_centered("anydesk-main", { class = "^([Aa]nydesk)$", title = "^(AnyDesk)$" }, {
    size        = { 1400, 850 },
    border_size = 0,
})

-- ── GeForce NOW (regole cumulative: base -> launcher / sessione di gioco) ────
hl.window_rule({
    name                 = "geforcenow-base",
    match                = { class = GEFORCE_CLASS },
    opacity              = OPAQUE,
    no_blur              = true,
    no_shadow            = true,
    idle_inhibit         = "focus",
    render_unfocused     = true,
    no_shortcuts_inhibit = true,
})

float_centered("geforcenow-launcher", {
    class = GEFORCE_CLASS,
    title = "^([Gg]e[Ff]orce [Nn][Oo][Ww])$",
}, {
    fullscreen = false,
    size       = { 1280, 820 },
})

hl.window_rule({
    name         = "geforcenow-stream",
    match        = { class = GEFORCE_CLASS, title = ".*(su|on) GeForce NOW.*" },
    fullscreen   = true,
    idle_inhibit = "always",
})

-- ════════════════════════════════════════════════════════════════════════════
-- LAYER RULES (Frosted Glass / Blur su Waybar, Rofi e Mako)
-- ════════════════════════════════════════════════════════════════════════════

hl.layer_rule({
    name         = "topbar-blur",
    match        = { namespace = "^topbar$" },
    blur         = true,
    ignore_alpha = 0.5,
})

hl.layer_rule({
    name         = "rofi-blur",
    match        = { namespace = "^rofi$" },
    blur         = true,
    ignore_alpha = 0.2,
    dim_around   = true,
    animation    = "popin 85%",
})

hl.layer_rule({
    name         = "mako-blur",
    match        = { namespace = "^notifications$" },
    blur         = true,
    ignore_alpha = 0.5,
})
