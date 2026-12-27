# Enyxma Hyprland

> **Language:** **English** | [Türkçe](./README.tr.md)

Pure Lua configuration framework for Hyprland 0.56+ using the native `hl.dsp.*` dispatcher API.

## Install

### NixOS Flake

Add the flake input:

```nix
inputs.enyxma-hyprland.url = "git+https://codeberg.org/enyxma/hyprland";
```

NixOS module:

```nix
imports = [ inputs.enyxma-hyprland.nixosModules.default ];
enyxma.desktop.hyprland.enable = true;
```

Home Manager module:

```nix
imports = [ inputs.enyxma-hyprland.homeManagerModules.default ];
enyxma.desktop.hyprland = {
  enable = true;
  # Optional: set false if you manage shell/terminal configs elsewhere (e.g. enyxma.terminal)
  # terminal.enable = false;
  # Optional local checkout for live edits:
  # sourcePath = "/path/to/enyxma/hyprland";
};
```

### Other Linux Distributions

When cloned directly, Enyxma Hyprland owns `~/.config/hypr/` and optionally reads `~/.config/enyxma/settings.json`. The Nix Home Manager module also provides optional shell/terminal defaults (disable with `terminal.enable = false`).

```bash
git clone https://codeberg.org/enyxma/hyprland ~/.config/hypr && \
  cd ~/.config/hypr && \
  ./scripts/doctor.sh
```

`scripts/doctor.sh` is read-only and lists missing tools alongside their impact.

## Architecture

- **Pure Lua:** Runs directly on Hyprland's Lua API with no legacy `.conf` bridge.
- **Live Settings Sync:** Reads default terminal, file manager, `kbLayout`, and fullscreen Auto HDR from `~/.config/enyxma/settings.json` with safe fallbacks.
- **Hardware Agnostic:** No hardcoded GPU paths or output names; adapts automatically between VMs and high-refresh monitors.
- **Conflict Guard:** `scripts/check-binds.py` blocks duplicate keybinds before commit.

## Dependencies

| Binary | Level | If missing |
| :--- | :--- | :--- |
| `Hyprland` 0.56+ | Required | Session cannot load `hyprland.lua` |
| `hyprctl` | Required | Live reload and settings IPC fail |
| `lua` | Optional | Only needed for `just check` syntax validation |
| `kitty` or `foot` | Optional | `SUPER + Return` does nothing |
| `hyprlock`, `hypridle` | Optional | Lock screen and idle timers disabled |
| `wpctl`, `brightnessctl`, `playerctl` | Optional | Volume, backlight, and media keys ignored |
| `wl-copy`, `cliphist`, `notify-send` | Optional | Clipboard history and notifications disabled |
| `enyxma-shell-ipc`, `enyxma-record` | Optional | Shell panels and recorder binds ignored |

## Keybinds

### Applications & Shell

| Key | Action |
| :--- | :--- |
| `SUPER + Return` | Default terminal |
| `SUPER + Q` / `SUPER + SHIFT + Q` | Close / force-kill window |
| `SUPER + E` / `SUPER + Y` | File manager / Yazi |
| `SUPER + Space` | Enyxma Omni Launcher |
| `SUPER + Tab` | Workspace & window overview |
| `SUPER + I` | Enyxma Settings |
| `SUPER + K` | Enyxma Kit |
| `SUPER + T` / `SUPER + SHIFT + T` | Switch theme / wallpaper picker |
| `SUPER + N` / `SUPER + D` / `SUPER + B` | Notifications / Control Center / Top Bar |
| `SUPER + L` / `SUPER + SHIFT + E` | Lock screen / session menu |
| `SUPER + SHIFT + V` | Clipboard history |
| `SUPER + SHIFT + R` | Reload Hyprland |

### Window, Screen & Capture

| Key | Action |
| :--- | :--- |
| `SUPER + F` / `SUPER + SHIFT + F` | Fullscreen / maximize |
| `SUPER + V` / `SUPER + P` / `SUPER + SHIFT + P` | Float / pseudotile / pin |
| `SUPER + G` / `SUPER + ALT + G` | Gaming Mode scene toggle / cycle Scene Mode (Work · Gaming · Focus · Cinema) |
| `SUPER + SHIFT + G` | Tab group |
| `SUPER + 1..9, 0` / `SUPER + SHIFT + 1..9, 0` | Switch / move workspace |
| `SUPER + M` / `SUPER + SHIFT + M` | Toggle / send to `magic` workspace |
| `SUPER + Arrow` / `SHIFT` / `CTRL` | Focus / move / swap windows |
| `SUPER + Comma` / `Period` | Focus previous / next monitor |
| `Print` / `SUPER + SHIFT + S` | Screenshot / Enyxma Shot studio |
| `SUPER + SHIFT + O` | Enyxma Lens (OCR, translate, QR & color picker) |
| `SUPER + ALT + T` | Instant Screen Translate (Enyxma Lens) |
| `SUPER + ALT + R` / `SUPER + CTRL + R` | Record panel / start-stop recording |
| `SUPER + CTRL + P` / `SUPER + ALT + BackSpace` | Pause recording / save replay buffer |

## Development

```bash
just doctor    # Read-only dependency check
just check     # Lua syntax, Nix parse, and keybind conflict check
just reload    # Reload active Hyprland session
```

## License

GPL-3.0-or-later — [LICENSE](./LICENSE)
