# 🍏 MacBook Pro 13" (A1708 - Mid 2017) Linux Dotfiles & Hardware Tuning

> **Backup completo, driver personalizzati, ottimizzazioni kernel e configurazione Hyprland + Waybar su misura per Apple MacBookPro14,1.**

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=arch-linux&logoColor=white)](https://archlinux.org/)
[![Kernel](https://img.shields.io/badge/Kernel-Linux%207.3+-brightgreen)](https://kernel.org)
[![Hyprland](https://img.shields.io/badge/Wayland-Hyprland%200.57-00c853)](https://hyprland.org)
[![Scheduler](https://img.shields.io/badge/sched__ext-scx__lavd-orange)](https://github.com/sched-ext/scx)
[![Hardware](https://img.shields.io/badge/Model-MacBookPro14%2C1%20(A1708)-lightgrey)](https://everymac.com/systems/apple/macbook_pro/specs/macbook-pro-core-i5-2.3-13-mid-2017-two-thunderbolt-3-ports-non-touch-bar-specs.html)

---

## 📖 Indice
1. [Introduzione & Filosofia](#-introduzione--filosofia)
2. [Specifiche Tecniche del Laptop](#-specifiche-tecniche-del-laptop)
3. [Componenti Hardware Risolti & Driver Custom](#-componenti-hardware-risolti--driver-custom)
4. [Albero del Repository](#-albero-del-repository)
5. [Ambiente Grafico (Hyprland + Waybar)](#-ambiente-grafico-hyprland--waybar)
6. [Scorciatoie da Tastiera Principali](#-scorciatoie-da-tastiera-principali)
7. [Installazione e Ripristino Rapido](#-installazione-e-ripristino-rapido)
8. [Manutenzione e Script Inclusi](#-manutenzione-e-script-inclusi)

---

## 💡 Introduzione & Filosofia
Installare Linux su un Apple MacBook con architettura Intel recente richiede un lavoro approfondito su ogni singolo sottosistema hardware (audio codec Cirrus, fotocamera PCIe FaceTime HD, gestione termica SMC con ventola singola, stabilità Broadcom Wi-Fi e gestione scaling Retina).

Questo repository contiene:
- Il backup ad albero di **tutte le configurazioni di sistema e dotfiles** del computer.
- I driver kernel e le patch DKMS create su misura per far funzionare ogni periferica al 100%.
- Un'interfaccia moderna e reattiva con **Hyprland**, animazioni fluide su GPU Intel Iris 640 e una barra **Waybar** personalizzata con monitoraggio avanzato di batteria e hardware.

---

## 💻 Specifiche Tecniche del Laptop
| Parametro | Valore |
|---|---|
| **Dispositivo** | Apple MacBook Pro 13" (Metà 2017, Due porte Thunderbolt 3, No Touch Bar) |
| **Identificatore Modello** | `MacBookPro14,1` - Modello `A1708` |
| **Processore** | Intel Core i5-7360U (2 Core / 4 Thread, 2.30 GHz fino a 3.60 GHz) |
| **Grafica** | Intel Iris Plus Graphics 640 (Kaby Lake GT3e, 64 MB eDRAM) |
| **Display** | 13.3" IPS Retina 2560x1600 (227 ppi, Wide Color P3) |
| **Audio** | Codec Cirrus Logic CS8409 + CS4208 |
| **Wireless** | Broadcom BCM4350 PCIe 802.11ac + Bluetooth 4.2 |
| **Webcam** | Apple FaceTime HD Camera (PCIe Broadcom BCM15700A2) |
| **Tastiera & Trackpad** | Apple SPI Keyboard con retroilluminazione & Force Touch Trackpad |
| **Batteria & SMC** | Apple System Management Controller con bypass hardware e soglia carica |

---

## 🛠️ Componenti Hardware Risolti & Driver Custom

### 1. 🔋 Batteria & Soglia di Carica Hardware (AppleSMC Patch)
- **Problema**: Nei kernel moderni gli hook ACPI standard non consentivano l'impostazione di una soglia di carica massima per preservare la salute della batteria durante l'alimentazione fissa da scrivania.
- **Soluzione creata**: Patch dedicata al driver `applesmc-next-dkms` (`hardware-drivers/applesmc-battery-limit/`) che espone il sysfs `/sys/devices/platform/applesmc.768/charge_limit`.
- **Automazione**: Servizio systemd `macbook-charge-limit.service` e regola udev `99-macbook-charge-limit.rules` che bloccano automaticamente la carica all'**80%** (configurabile in `/etc/tlp.conf`).

### 2. 🔊 Scheda Audio Cirrus Logic (CS8409 / CS4208)
- **Problema**: Audio muto con i soli driver generici del kernel Linux e rottura API `codec->jacktbl` su Linux 7.3+.
- **Soluzione**: Driver DKMS `snd_hda_macbookpro` con patch Linux 7.3+ (`hardware-drivers/audio-cirrus-cs8409/fix-audio-permanent.sh`), opzione `options snd-hda-intel model=cs8409` (`etc/modprobe.d/alsa-base.conf`) e disattivazione del powersave audio in TLP.
- **Protezione aggiornamenti**: Pacman hook `etc/pacman.d/hooks/99-verify-macbook-dkms.hook` + `usr/local/bin/verify-macbook-dkms.sh` che verifica automaticamente dopo ogni update di `linux`/`dkms` che tutti e 3 i moduli critici (`applesmc-next`, `facetimehd`, `snd_hda_macbookpro`) siano `installed`.

### 3. 📷 Fotocamera FaceTime HD PCIe
- **Problema**: Webcam su bus PCIe proprietario non supportata da driver UVC standard e colori alterati senza calibrazione sensore.
- **Soluzione**: Modulo `facetimehd-dkms-git` con firmware `firmware.bin` e file di calibrazione reale **`1571_01XX.dat`** estratto dal driver Apple Boot Camp `041-89042` (`AppleCamera.sys`), installato in `/lib/firmware/facetimehd/1571_01XX.dat`.

### 4. 📶 Wi-Fi Broadcom BCM4350 & Bluetooth
- **Wi-Fi**: `NetworkManager` con backend `iwd`, `options brcmfmac p2pon=0 roamoff=1` (`etc/modprobe.d/iwlwifi-bcmfmac.conf`), power save disattivato via `70-wifi-powersave.rules`, regulatory domain `IT` con tutti i canali 2.4 GHz (1–13) e 5 GHz europei (36–64, 100–140) attivi.
- **Bluetooth**: Disabilitato intenzionalmente (`bluetooth.service` masked + `etc/modprobe.d/blacklist-bluetooth.conf`) per zero errori `hci0` al boot e consumi ridotti.

### 5. 🖥️ Display Retina & Calibrazione Colore
- **Display**: Risoluzione 2560x1600 a **10-bit nativi (`XRGB2101010`)**, scala **1.6** in Hyprland `0.57.2` con gestione nativa **Display P3 / Wide Color** via EDID (`cm = "edid"`, `supports_wide_color = 1`).
- **GPU & Media**: Intel Iris Plus 640 (`iHD` VA-API con HW decode H.264, HEVC 10-bit, VP9 8/10-bit; `av1` escluso in Firefox `user.js` e `mpv.conf`, `gfx.webrender.compositor = true` per compositing video su subsurface Wayland), parametri kernel `i915.enable_guc=2 i915.enable_psr=0 i915.enable_fbc=1 pcie_aspm=off`.

### 6. ⌨️ Tastiera Apple SPI, Trackpad & Lid Switch
- **Tastiera**: Scambio Alt/Command (`swap_opt_cmd=1` in `hid_apple.conf`), scambio Fn/Ctrl gestito unicamente da `keyd` (`etc/keyd/default.conf`, senza conflitti `hid_apple`/hwdb), retroilluminazione a 255 (`/usr/local/bin/kbd-backlight.sh`).
- **Trackpad**: Gesture nativa a **3 dita** (swipe orizzontale tra workspace stile macOS) in `hyprland.lua`.
- **Lid Switch (Clamshell Ibrido)**: `HandleLidSwitch=ignore` in `etc/systemd/logind.conf.d/10-lid.conf` (evita il freeze al resume S3 `deep` dell'A1708). In `binds.lua`, alla chiusura del coperchio disattiva `eDP-1` (vero clamshell che libera CRTC/GPU) se è collegato un monitor esterno, altrimenti spegne il pannello via DPMS; spegne/riaccende sempre `spi::kbd_backlight` e alla riapertura ripristina `eDP-1` (`hyprctl reload` se disabilitato, `dpms on` altrimenti).

### 7. ⚡ Prestazioni, Ventole, Thermald & Scheduler `sched_ext`
- **TLP (`etc/tlp.conf`)**: Su presa AC (`PRF`) CPU sbloccata al **100%** (3.6 GHz Turbo con `EPP=balance_performance` + `CPU_HWP_DYN_BOOST=1`: massimo boost istantaneo sotto carico ma idle/navigazione sotto i 62°C) e GPU Iris Plus 640 a **1000 MHz**; a batteria (`BAL`) `CPU_MAX_PERF=75` (race-to-idle senza Turbo).
- **Ventole & Thermald (`etc/mbpfan.conf`, `etc/thermald/thermal-conf.xml`)**: Pipeline termica coordinata senza sovrapposizioni: `mbpfan` gestisce il raffreddamento attivo tra **50°C** (1200 RPM), **62°C** (rampa progressiva) e **84°C** (7200 RPM max, `polling_interval=1`); `thermald --adaptive` (con `ProductName=MacBookPro14,1`, `Preference=PERFORMANCE`) interviene in modo passivo (RAPL → `intel_pstate` → `intel_powerclamp`) solo **≥ 85°C**, lasciando alla ventola pieno margine senza strozzare prematuramente la CPU.
- **Scheduler (`etc/default/scx`)**: **`scx_lavd --autopilot`** (`scx-scheds` via `scx.service`) per massima fluidità di Hyprland, PipeWire e input sul dual-core 4-thread anche sotto carico pesante.
- **Sistema**: NTP attivo (`systemd-timesyncd`), partizione EFI `/boot` in `noauto,x-systemd.automount` (`etc/fstab`, salta `fsck.vfat` al boot), cache Firefox in `tmpfs` 512 MB (`384 MB` max in `user.js`), `sysctl` no-swap (`etc/sysctl.d/99-memory-noswap.conf`), `journald` limitato a `200M` (`etc/systemd/journald.conf.d/00-size.conf`).

---

## 🌳 Albero del Repository
```
MacbookProA1708/
├── README.md                              # Documentazione principale completa
├── install.sh                             # Script di ripristino automatico
├── .gitignore                             # Regole di esclusione dati sensibili
├── packages/                              # Elenco pacchetti installati
│   ├── pkglist-native.txt                 # Pacchetti ufficiali Arch Linux (pacman)
│   └── pkglist-aur.txt                    # Pacchetti AUR (yay)
├── etc/                                   # Configurazioni di sistema (/etc)
│   ├── default/grub                       # Parametri kernel i915, pcie_aspm
│   ├── environment                        # Variabili di sessione Wayland & Qt
│   ├── fstab                              # Punti di mount e tmpfs Firefox
│   ├── makepkg.conf                       # Flag compilazione gcc -march=native
│   ├── mkinitcpio.conf                    # Moduli i915, hid_apple, nvme, lz4
│   ├── keyd/default.conf                  # Mappatura tasti Fn / Ctrl
│   ├── modprobe.d/                        # Opzioni kernel audio, wifi, apple
│   ├── systemd/system/                    # Servizio limite carica batteria SMC
│   ├── tlp.conf                           # Ottimizzazione energetica e termica
│   ├── tlp.d/99-usb-wake.conf             # Regole autosuspend USB
│   └── udev/                              # Regole udev (wifi, webcam, brightness)
├── home/                                  # Dotfiles dell'utente (~/)
│   ├── .bashrc & .zshrc                   # Configurazioni shell ZSH con fzf e autosuggestions
│   ├── .dir_colors                        # Palette colori terminale
│   ├── battery.sh & battery_tooltip.sh    # Notifiche batteria avanzate Nord Theme
│   ├── update.sh                          # Script aggiornamento mirrorlist + yay
│   ├── scripts/                           # Script di gestione alimentazione e display
│   ├── .local/bin/                        # Script OSD volume e luminosità (wob)
│   ├── .local/share/icc/                  # Profili colore Retina ICC
│   └── .config/                           # Configurazioni applicazioni Wayland
│       ├── hypr/                          # Hyprland (Lua config, binds, execs, rules)
│       ├── waybar/                        # Barra di stato personalizzata + arch-script.sh
│       ├── fastfetch/                     # System info con logo kitty-icat, IP e Boot Time
│       ├── mpv/                           # Player video con vo=gpu e decodifica VAAPI
│       ├── rofi/                          # App launcher e power menu
│       ├── kitty/ & foot/                 # Emulatori di terminale
│       ├── mako/                          # Demone notifiche
│       ├── wob/                           # Overlay OSD
│       ├── cava/                          # Visualizzatore spettro audio
│       └── yay/                           # Configurazione AUR mirror (vaur.butterfly.so)
├── hardware-drivers/                      # Patch, driver custom e guide
│   ├── applesmc-battery-limit/            # Sorgenti C e patch driver AppleSMC
│   ├── audio-cirrus-cs8409/               # Script compilazione driver audio
│   ├── facetimehd-camera/                 # Note e regole webcam FaceTime HD
│   ├── wifi-broadcom-bcm4350/             # Parametri stabilità Wi-Fi Broadcom
│   ├── display-retina-a1708/              # EDID e profili colore ICC
│   └── keyboard-trackpad/                 # Retroilluminazione e mapping tasti
└── docs/                                  # Documentazione approfondita
    ├── HARDWARE_DEEP_DIVE.md              # Analisi approfondita di ogni fix kernel
    ├── HYPRLAND_WAYBAR_SETUP.md           # Guida all'ambiente Hyprland
    └── REINSTALLATION_GUIDE.md            # Guida alla reinstallazione da zero
```

---

## 🎨 Ambiente Grafico (Hyprland + Waybar)
L'ambiente desktop è configurato in **Lua nativo** (`~/.config/hypr/hyprland.lua`) e sfrutta la piena accelerazione grafica hardware di Intel Iris 640 tramite driver `iHD` e backend Wayland nativo.

- **Compositor**: Hyprland con blur attivo, bordi eleganti e animazioni fluide.
- **Status Bar**: Waybar tematizzata con visualizzazione carico CPU, memoria, volume, batteria con stato percentuale reale e data/ora.
- **Launcher**: **Rofi Wayland nativo** (`2.1.2`) con tema Nord Frosted Glass card (`nord-card.rasi`), `dim_around` e animazione `popin 85%` su Hyprland (`rules.lua`).
- **OSD**: Wob per regolazione istantanea di volume e luminosità dello schermo.
- **Notifiche & Polkit**: Mako integrato con lo script di monitoraggio batteria; autenticazione Polkit nativa Wayland via `hyprpolkitagent.service` (`systemd --user`).

---

## ⌨️ Scorciatoie da Tastiera Principali
| Scorciatoia | Funzione |
|---|---|
| `SUPER + Return` | Apri terminale **Kitty** |
| `SUPER + D` | Apri lanciatore applicazioni (**Rofi**) |
| `SUPER + V` | Cronologia appunti (**cliphist** + Rofi) |
| `SUPER + B` | Apri browser **Firefox Developer Edition** |
| `SUPER + N` | Apri file manager **Nemo** |
| `SUPER + S` | Apri editor Markdown **Apostrophe** (opacità 100%, `no_blur`, `hunspell-it`/`en_us` + `pandoc-cli`, ottimizzato Retina) |
| `SUPER + SHIFT + S` | Avvia screensaver **hyprdvd** |
| `SUPER + Q` | Chiudi finestra attiva |
| `SUPER + O` | Modalità Finestra Fluttuante (Floating centrata 900x600) |
| `SUPER + F` | Schermo intero (Fullscreen toggle) |
| `SUPER + Z` | Cattura screenshot con **Hyprshot** |
| `SUPER + I` | Mostra notifica dettagliata salute batteria e consumi in Watt |
| `SUPER + W` | Toggle luce notturna (**hyprsunset** via `gammastep.sh`) |
| `SUPER + A` | Ricarica barra **Waybar** |
| `SUPER + SHIFT + E` | Menù spegnimento / riavvio (**rofi-power.sh**) |

---

## 🚀 Installazione e Ripristino Rapido
Per ripristinare tutte le configurazioni su una nuova installazione di Arch Linux:

```bash
# 1. Clona il repository
git clone https://github.com/Ubermensch85/MacbookProA1708.git
cd MacbookProA1708

# 2. Installa i pacchetti (opzionale se già presenti)
sudo pacman -S --needed - < packages/pkglist-native.txt
yay -S --needed - < packages/pkglist-aur.txt

# 3. Esegui lo script di installazione automatica
chmod +x install.sh
./install.sh
```

---

## 🛠️ Manutenzione e Script Inclusi
- `home/.config/yay/config.json`: Configurazione `yay` con mirror AUR alternativo **`https://vaur.butterfly.so`** (`aururl` e `aurrpcurl` -> `https://vaur.butterfly.so/rpc?`), applicata con `yay -Y --aururl https://vaur.butterfly.so --aurrpcurl https://vaur.butterfly.so/rpc --save` e pulizia cache AUR (`yay -Scc --aur`).
- `home/update.sh`: Aggiorna automaticamente la lista dei mirror più veloci italiani ed europei con `rate-mirrors` o `reflector`, aggiorna il sistema con `yay`, pulisce la cache e rigenera GRUB.
- `home/battery_tooltip.sh`: Genera una notifica con salute percentuale reale della batteria calcolata rispetto al design capacity nominale, stato di carica e wattaggio istantaneo assorbito.
- `home/scripts/set-charge-limit.sh`: Imposta manualmente o automaticamente il tetto di carica all'80% direttamente nel chip SMC.
- `home/scripts/apply-hardware-optimizations.sh`: Riapplica in qualsiasi momento le ottimizzazioni di frequenza GPU, ASPM e parametri GRUB.
- `home/.config/waybar/arch-script.sh` & `home/.config/fastfetch/config.jsonc`: Popup system info dall'icona Arch su Waybar (finestra floating `660×360` centrata) con `fastfetch`, immagine tramite `kitty-icat`, IP locale, Boot Time e ricentraggio automatico su `SIGWINCH`.
- `home/scripts/skytg24.sh`, `home/scripts/telemia.sh` & `home/scripts/bugalalla.sh` (alias/funzioni `skytg24`, `telemia`, `bugalalla` in `.zshrc`): Dirette streaming in PIP floating `480×270` in alto a destra (`--wayland-app-id=mpv-pip`, Sky TG24 tramite API diretta Sky, Twitch via `streamlink`, `vo=gpu` + `hwdec=vaapi`). Su terminali `kitty` (sia tiled che floating), imposta `noswallow` (escluso da `swallow_exception_regex`), parcheggia la finestra su `special:swallow` tramite `hyprctl dispatch` Lua e ripristina finestra e titolo alla chiusura di `mpv`.
