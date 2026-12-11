<div align="center">

# GLavaKurve Visualizer

**A Wayland-native audio visualizer for KDE Plasma 6 — combining GLava's visual styles, Kurve's smooth curves, and CAVA's PipeWire engine.**

[![KDE Plasma 6](https://img.shields.io/badge/KDE-Plasma%206-1d99f3?style=flat-square&logo=kde)](https://kde.org/plasma-desktop/)
[![Wayland Native](https://img.shields.io/badge/Display-Wayland%20Native-orange?style=flat-square)](https://wayland.freedesktop.org/)
[![PipeWire + CAVA](https://img.shields.io/badge/Audio-PipeWire%20%2B%20CAVA-6c5ce7?style=flat-square)](https://github.com/karlstav/cava)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue?style=flat-square)](LICENSE)

<br>

<img src="screenshots/preview.png" alt="GLavaKurve Visualizer running on KDE Plasma 6" width="90%">

<sub>GLavaKurve Visualizer running directly on a Plasma 6 Wayland desktop with transparent background mode enabled.</sub>

</div>

> [!NOTE]
> **Cross-distro & zero compilation.** GLavaKurve is written in pure QML and Python — no C/C++ builds required. The same `.plasmoid` package works on any Linux distribution running **KDE Plasma 6**, **PipeWire**, and **CAVA**.

<div align="center">

[How it works](#how-it-works) · [Visual modes](#visual-modes) · [All options](#configuration-options) · [Dependencies](#dependencies) · [Installation](#installation) · [Troubleshooting](#troubleshooting)

</div>

<br>

<table>
<tr>
<td width="25%" valign="top">

### 🎨 5 Visual Modes

Switch live between **GLava Bars**, **Mirrored Bars**, **Kurve Wave**, **GLava Radial**, and **GLava Graph** with a single left-click on the widget.

</td>
<td width="25%" valign="top">

### ⚡ On-Demand CPU

`cava` spawns only while the widget is connected and sleeps automatically on silence (`sleep_timer = 1`), keeping idle CPU and GPU usage near zero.

</td>
<td width="25%" valign="top">

### 🪟 Wayland Native

Renders directly on Plasma 6's native QML Canvas with floating transparent wallpaper mode — no XWayland bridges or KWin window-rule hacks.

</td>
<td width="25%" valign="top">

### 🎛️ Live Tuning

Adjust bar count, FPS cap, sensitivity, Monstercat smoothing, bass mirroring, and custom hex gradients on the fly from Plasma's settings dialog.

</td>
</tr>
</table>

---

## How it works

GLavaKurve splits audio capture from rendering so Plasma stays responsive across both desktop overlays and panels:

1. **Capture (`CAVA` + `PipeWire`):** CAVA taps your active PipeWire audio sink natively and outputs normalized frequency frames.
2. **On-Demand Bridge (`systemd --user`):** A lightweight Python `asyncio` WebSocket server (`127.0.0.1:18432`) launches `cava` only when a widget connects and terminates it 2 seconds after disconnection.
3. **Render (`Plasma 6 QML Canvas`):** `VisualizerCanvas.qml` applies attack/decay smoothing and renders your chosen style directly in Plasma, automatically halting repaints during silence.

---

## Visual modes

| Mode | Style | Description |
| :--- | :--- | :--- |
| `0` | **GLava Bars** | Classic vertical spectrum bars with optional falling peak caps |
| `1` | **Mirrored Bars** | Vertically centered bars pulsing symmetrically up and down |
| `2` | **Kurve Wave** | Smooth quadratic Bézier waveform with translucent vertical fill |
| `3` | **GLava Radial** | Full 360° mirrored circular ring that breathes with bass energy |
| `4` | **GLava Graph** | Sharp polygonal spectrum outline with subtle gradient fill |

---

## Configuration options

Right-click the widget and choose **Configure GLavaKurve Visualizer...** to customize any of the 14 built-in settings:

### Appearance & Layout

| Option | Type / Values | Default | What it does |
| :--- | :--- | :--- | :--- |
| **Visual Style** | `Bars` · `Mirrored` · `Kurve Wave` · `Radial` · `Graph` | `Kurve Wave` | Chooses the active rendering engine |
| **Color Theme** | `Monochrome` · `System Accent` · `GLava Neon` · `Custom` | `Monochrome` | Switches between silver/white, Plasma accent, cyan-violet, or custom colors |
| **Custom Base Color** | Hex color (`#RRGGBB`) | `#00e5ff` | Low-end gradient color (active when Color Theme is set to `Custom`) |
| **Custom Peak Color** | Hex color (`#RRGGBB`) | `#b388ff` | High-end / peak gradient color (active when Color Theme is set to `Custom`) |
| **Bar Spacing** | `0` – `12 px` | `3 px` | Horizontal gap between bars in Bars and Mirrored Bars modes |
| **Panel Width** | `100` – `600 px` (step `20`) | `220 px` | Preferred width when placed inside a horizontal Plasma panel |
| **Transparent Floating Background** | `On` / `Off` | `On` | Removes Plasma's widget frame so the visualizer floats directly over your wallpaper |

### Audio Engine & Behavior

| Option | Type / Values | Default | What it does |
| :--- | :--- | :--- | :--- |
| **Frequency Bars** | `12` – `96` (step `4`) | `40` | Number of frequency bands requested live from CAVA |
| **Framerate Cap (FPS)** | `20` – `60 FPS` (step `5`) | `45 FPS` | Caps CAVA's frame rate to balance smoothness and battery life |
| **Sensitivity** | `25%` – `300%` (step `10%`) | `100%` | Scales input gain (CAVA `autosens` remains enabled) |
| **Monstercat Filter** | `On` / `Off` | `On` | Enables CAVA's Monstercat smoothing for more cohesive wave shapes |
| **Show Falling Peak Caps** | `On` / `Off` | `On` | Draws gravity-falling peak lines above each bar in GLava Bars mode |
| **Mirror Spectrum Horizontally** | `On` / `Off` | `Off` | Places bass frequencies in the center and mirrors high frequencies outward |
| **Left-Click to Cycle Styles** | `On` / `Off` | `On` | Lets you left-click directly on the widget to cycle through all 5 visual modes |

---

## Dependencies

Requires **KDE Plasma 6**, **PipeWire**, **CAVA**, **Qt6 WebSockets**, and **Python 3** (`websockets >= 13.0`):

| Distribution | Install Command |
| :--- | :--- |
| **Arch Linux / EndeavourOS / CachyOS** | `sudo pacman -S --needed cava qt6-websockets python-websockets` |
| **Fedora KDE** | `sudo dnf install cava qt6-qtwebsockets python3-websockets` |
| **Debian 13+ / Kubuntu / KDE neon / TUXEDO OS** | `sudo apt install cava qml6-module-qtwebsockets python3-websockets` |
| **openSUSE Tumbleweed** | `sudo zypper install cava qt6-websockets-imports python3-websockets` |

---

## Installation

### Method 1: Clone & Install (Recommended)

Installs the Plasma 6 widget, copies the on-demand CAVA bridge, and enables the `systemd --user` service in one step:

```bash
git clone https://github.com/klein-moretti38/plasma-glavakurve.git
cd plasma-glavakurve
./install.sh
```

Then right-click your desktop or panel → **Enter Edit Mode** → **Add or Manage Widgets** → search **`GLavaKurve Visualizer`**.

### Method 2: Install from `.plasmoid` Release

1. Install the [dependencies](#dependencies) for your distribution.
2. Download `com.shuaib.glavakurve-v1.0.0.plasmoid` from the [Releases](https://github.com/klein-moretti38/plasma-glavakurve/releases) page.
3. Install the widget package:
   ```bash
   kpackagetool6 --type Plasma/Applet --install com.shuaib.glavakurve-v1.0.0.plasmoid
   ```
4. Install and start the bridge from the `bridge/` folder:
   ```bash
   install -Dm755 bridge/glavakurve-bridge.py ~/.local/bin/glavakurve-bridge.py
   install -Dm644 bridge/glavakurve-bridge.service ~/.config/systemd/user/glavakurve-bridge.service
   systemctl --user daemon-reload
   systemctl --user enable --now glavakurve-bridge.service
   ```

### Uninstall

```bash
./install.sh --uninstall
```

---

## Troubleshooting

> [!TIP]
> If the widget displays **`Waiting for glavakurve-bridge...`**, check or restart the background user service:
> ```bash
> systemctl --user status glavakurve-bridge.service --no-pager
> systemctl --user restart glavakurve-bridge.service
> ```

- **Widget looks unchanged or blank after upgrading:** Reload Plasma's QML cache with `systemctl --user restart plasma-plasmashell.service`.
- **No movement while audio is playing:** Verify `cava` is active (`pgrep -a cava`) and confirm PipeWire is handling your audio output (`pactl info | grep "Server Name"`).

---

<div align="center">
<sub>Built for KDE Plasma 6 on Arch Linux. Released under the GPL-3.0 License.</sub>
</div>
