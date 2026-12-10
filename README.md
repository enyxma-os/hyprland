# Enyxma Hyprland (`v0.2.1`)

> **Language / Dil:** **English** | [Türkçe](./README.tr.md)

A standalone, modular, and NixOS Flake-compatible window manager ecosystem written in pure Lua for Hyprland 0.56+ using the `hl.dsp.*` dispatcher API.

---

## Architectural Features

- **Pure Lua Standard:** All configuration runs directly on Hyprland's C++ Lua bindings without legacy config files.
- **Live Enyxma Shell Integration:**
  - Dynamically reads default terminal, file manager, `kbLayout`, and fullscreen Auto HDR (`render.cm_auto_hdr`) from `~/.config/enyxma/settings.json` with `ENYXMA_KB_LAYOUT` and `"us"` fallbacks.
  - Automatically detects `~/.config/enyxma/hypridle.conf` at login for lock and DPMS management synchronized with Enyxma Settings.
  - Applies Enyxma Settings 2.0 changes live via `hyprctl eval` and opens Enyxma Kit (`SUPER + K`) via `Utils.qs_ipc` without restarts.
- **Nix Flake & `mkDefault` Modules:** Provides both NixOS (`nixosModules.default`) and Home Manager (`homeManagerModules.default`) modules with `mkDefault` options and live local `sourcePath` mode.
- **Isolated Namespace:** Uses the `enyxma.desktop.hyprland` namespace to prevent collisions with external Flake modules.
- **Automatic Conflict Checking:** A local keybind scanner catches duplicate bindings before commit.
- **Hardware Agnostic:** No hardcoded GPU paths or monitor output names. Adapts to software cursors in VMs and high refresh rates on bare metal.
- **Smart Tiling & Universal App Chain:** Dwindle layout with smart spiral splits and automatic fallback detection for terminals, file managers, and launchers.

---

## Directory Structure

```text
.
├── configs/               # Static configs (fastfetch, foot, hypridle, hyprlock, kitty, starship)
├── default.nix            # Standalone Nix package derivation
├── flake.nix              # Nix Flake entry point and module outputs
├── home-module.nix        # Home Manager user-level module
├── Justfile               # Management and verification tasks
├── LICENSE                # GPL-3.0-or-later license text
├── nixos-module.nix       # NixOS system-level desktop module
├── README.md              # Documentation (English)
├── README.tr.md           # Documentation (Turkish)
├── hyprland.lua           # Main entry point and safe module loader
├── lua
│   ├── core
│   │   ├── autostart.lua  # Background services, hypridle, and env vars
│   │   └── hardware.lua   # Hardware, monitors, dynamic kb_layout, and cursor
│   ├── lib
│   │   └── utils.lua      # Async helpers, settings.json reader, and Utils.qs_ipc
│   ├── ui
│   │   └── theme.lua      # Colors, bezier curves, animations, and dwindle
│   └── wm
│       ├── apps/          # App-specific rules (browsers, dev, gaming, media, system)
│       ├── binds.lua      # Keybinds, dynamic settings.json reader, and clipboard
│       ├── events.lua     # GamingMode, Zen mode, and smart window events
│       └── rules.lua      # Window rules and layer rules
└── scripts
    ├── brightness.sh      # Brightness helper
    ├── check-binds.py     # Automatic keybind conflict checker
    ├── codium-safe.sh     # Safe Codium wrapper
    └── doctor.sh          # Read-only dependency and session preflight check
```

---

## Keybind Reference

### Applications & System

| Key | Action |
| :--- | :--- |
| SUPER + Return | Launch default terminal |
| SUPER + Q | Close active window |
| SUPER + SHIFT + Q | Force-kill active window |
| SUPER + E | Open default file manager |
| SUPER + Y | Open Yazi file manager in terminal |
| SUPER + R | Open application launcher |
| SUPER + W | Open web browser |
| SUPER + L | Lock screen |
| SUPER + I | Toggle Enyxma Settings 2.0 |
| SUPER + K | Toggle Enyxma Kit — shortcuts, commands, and developer tools |
| SUPER + T | Cycle between Gotham and Dynamic themes |
| SUPER + SHIFT + T | Open wallpaper gallery |
| SUPER + S | Toggle local AI sidebar |
| SUPER + SHIFT + V | Open clipboard history menu |
| SUPER + SHIFT + R | Reload Hyprland configuration |
| SUPER + SHIFT + E | Exit session |
| SUPER + N | Toggle Enyxma Notification Center |
| SUPER + D | Toggle Enyxma Control Center |
| SUPER + B | Toggle Enyxma Top Bar |
| SUPER + Space | Open Enyxma Omni Launcher |
| SUPER + ALT + Space | Open launcher menu |

### Screenshots

| Key | Action |
| :--- | :--- |
| Print | Capture full screen to clipboard |
| SHIFT + Print | Capture region and open Enyxma Shot editor |
| SUPER + SHIFT + S | Open Enyxma Shot & Mockup studio |
| SUPER + ALT + S | Save full-screen capture directly to file |
| SUPER + Print | Capture region and open Enyxma Shot editor |

### Window Management

| Key | Action |
| :--- | :--- |
| SUPER + F | Toggle fullscreen |
| SUPER + SHIFT + F | Maximize window |
| SUPER + V | Toggle floating |
| SUPER + P | Toggle pseudotiling |
| SUPER + SHIFT + P | Pin active window |
| SUPER + J | Toggle split direction |
| SUPER + G | Gaming Mode — toggle blur and animations off |
| SUPER + SHIFT + G | Toggle tab group |
| ALT + Tab | Focus previous workspace |
| ALT + SHIFT + Tab | Focus previous occupied workspace (`e-1`) |
| SUPER + C | Center floating window |

### Directional Focus & Sizing

| Key | Action |
| :--- | :--- |
| SUPER + Arrow Keys | Move focus |
| SUPER + SHIFT + Arrow Keys | Move window |
| SUPER + CTRL + Arrow Keys | Swap windows |
| SUPER + SHIFT + CTRL + Arrow Keys | Resize window |

### Multi-Monitor

| Key | Action |
| :--- | :--- |
| SUPER + Comma | Focus previous monitor |
| SUPER + Period | Focus next monitor |
| SUPER + SHIFT + Comma | Move window to previous monitor |
| SUPER + SHIFT + Period | Move window to next monitor |

### Workspaces

| Key | Action |
| :--- | :--- |
| SUPER + 1..9, 0 | Switch to workspace |
| SUPER + SHIFT + 1..9, 0 | Move window to workspace |
| SUPER + M | Toggle special workspace (`magic`) |
| SUPER + SHIFT + M | Send window to special workspace (`magic`) |
| SUPER + ALT + R | Toggle Enyxma Record panel |
| SUPER + CTRL + R | Start/stop screen recording |
| SUPER + CTRL + P | Pause/resume screen recording |
| SUPER + ALT + BackSpace | Save replay buffer |
| SUPER + Mouse Wheel | Cycle workspaces |

### Mouse Actions

| Key | Action |
| :--- | :--- |
| SUPER + Left Click | Drag window |
| SUPER + Right Click | Resize window |

---

## Installation & Integration

Enyxma Hyprland is a standalone **Lego piece**: it only owns `~/.config/hypr/` and reads `~/.config/enyxma/settings.json` when present, so it works both standalone and alongside Enyxma Shell / Record without config collisions.

### 1. Standalone / Any Linux Distribution

Clone directly into your Hyprland config directory and run the read-only dependency check:

```bash
# 1. Clone into ~/.config/hypr
git clone https://codeberg.org/enyxma/hyprland ~/.config/hypr
cd ~/.config/hypr

# 2. Check required & optional binaries (read-only, zero side effects)
./scripts/doctor.sh
```

> **Note:** `scripts/doctor.sh` never modifies your system. Install any `[FAIL]` items via your distro's package manager (`pacman`, `dnf`, `apt`, `nix`). Optional tools (`[WARN]`) degrade cleanly without crashing your session.

### 2. Dependencies

| Binary | Level | Purpose & Fallback Behavior |
| :--- | :--- | :--- |
| `Hyprland` (0.56+) | **Required** | Compositor with native Lua API (`hl.dsp.*`) |
| `hyprctl` | **Required** | IPC control and live settings reload |
| `lua` | **Required** | Lua syntax checks (`just check`) |
| `kitty` or `foot` | Optional | Default terminal (`SUPER + Return`) |
| `hyprlock`, `hypridle` | Optional | Lock screen (`SUPER + L`) and idle automation |
| `wpctl`, `brightnessctl`, `playerctl` | Optional | Volume, backlight, and media keys |
| `wl-copy`, `cliphist`, `notify-send` | Optional | Clipboard history and desktop notifications |
| `enyxma-shell-ipc`, `enyxma-record` | Optional | Enyxma Shell (`SUPER + I` / `SUPER + K`) and screen recorder binds |

### 3. NixOS & Flake Integration

Add as an input to your `flake.nix`:

```nix
inputs = {
  enyxma-hyprland.url = "git+https://codeberg.org/enyxma/hyprland";
};
```

#### As a NixOS System Module

```nix
imports = [
  inputs.enyxma-hyprland.nixosModules.default
];

enyxma.desktop.hyprland.enable = true;
```

#### As a Home Manager Module

```nix
imports = [
  inputs.enyxma-hyprland.homeManagerModules.default
];

enyxma.desktop.hyprland = {
  enable = true;
  # Optional local path for live development:
  # sourcePath = "/home/username/Projects/enyxma/hyprland";
};
```

---

## Management Commands

```bash
just doctor    # Read-only dependency and session preflight check
just check     # Test Lua syntax, Nix checks, and keybind conflicts
just reload    # Reload local Hyprland session
just sync      # Run checks and push
```

---

## License

GPL-3.0-or-later — See [LICENSE](./LICENSE) for details. Copyright © 2026 Enyxma OS Contributors.
