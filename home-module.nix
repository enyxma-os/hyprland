{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf mkEnableOption mkOption types;
  cfg = config.enyxma.desktop.hyprland;

  effectiveSourcePath =
    if cfg.sourcePath != null && cfg.sourcePath != ""
    then cfg.sourcePath
    else config.enyxma.hyprland.sourcePath;

  resolveSource = storePath: relPath:
    if effectiveSourcePath != null && effectiveSourcePath != ""
    then config.lib.file.mkOutOfStoreSymlink "${effectiveSourcePath}/${relPath}"
    else storePath;

  enyxmaAliases = {
    ls = "eza --icons --git -a";
    lt = "eza --tree --level=2 --icons";
    ll = "eza --icons --git -lha --group-directories-first --time-style=long-iso";
    l = "eza --icons --git -lh --group-directories-first";
    la = "eza --icons --git -lha --group-directories-first";
    cat = "bat";
    grep = "rg";
    find = "fd";
    cd = "z";

    update = "nh os switch";
    clean = "nh clean all";

    shell-safe = "systemd-run --user --scope -p PrivateNetwork=true bash";
    pnpm-safe = "systemd-run --user --scope -p PrivateNetwork=true pnpm";

    lg = "lazygit";
    v = "nvim";

    code = "$HOME/.config/hypr/scripts/codium-safe.sh";
    codium = "$HOME/.config/hypr/scripts/codium-safe.sh";
  };
in {
  options.enyxma.desktop.hyprland = {
    enable = mkEnableOption "Enyxma Hyprland user configuration and files";

    sourcePath = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "/home/username/Projects/enyxma/hyprland";
      description = "Yerel gelistirme dizini yolu. Belirtilirse canli duzenleme modu aktif olur.";
    };

    terminal = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enyxma modern terminal profili, starship prompt, fastfetch ve kisayollari aktif eder.";
      };
    };
  };

  options.enyxma.hyprland = {
    enable = mkEnableOption "Enyxma Hyprland alias";
    sourcePath = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Yerel gelistirme dizini yolu.";
    };
  };

  config = mkIf (cfg.enable || config.enyxma.hyprland.enable) (lib.mkMerge [
    {
      xdg.configFile."hypr/hyprland.lua".source = lib.mkDefault (resolveSource ./hyprland.lua "hyprland.lua");
      xdg.configFile."hypr/lua".source = lib.mkDefault (resolveSource ./lua "lua");
      xdg.configFile."hypr/hypridle.conf".source = lib.mkDefault (resolveSource ./configs/hypridle.conf "configs/hypridle.conf");
      xdg.configFile."hypr/scripts".source = lib.mkDefault (resolveSource ./scripts "scripts");

      home.activation.seedHyprlock = lib.hm.dag.entryAfter ["writeBoundary"] ''
        mkdir -p "$HOME/.config/hypr"
        if [ ! -e "$HOME/.config/hypr/hyprlock.conf" ] || [ -L "$HOME/.config/hypr/hyprlock.conf" ]; then
          rm -f "$HOME/.config/hypr/hyprlock.conf"
          cp -f ${./configs/hyprlock.conf} "$HOME/.config/hypr/hyprlock.conf"
          chmod 0644 "$HOME/.config/hypr/hyprlock.conf"
        fi
      '';

      home.activation.createScreenshotsDir = lib.hm.dag.entryAfter ["writeBoundary"] ''
        mkdir -p "$HOME/Pictures/Screenshots"
      '';
    }
    (mkIf cfg.terminal.enable {
      xdg.configFile."fastfetch/config.jsonc".source = lib.mkDefault (resolveSource ./configs/fastfetch.jsonc "configs/fastfetch.jsonc");
      xdg.configFile."kitty/kitty.conf".source = lib.mkDefault (resolveSource ./configs/kitty.conf "configs/kitty.conf");

      home.activation.seedTerminalThemeFiles = lib.hm.dag.entryAfter ["writeBoundary"] ''
        mkdir -p "$HOME/.config/foot"
        if [ ! -e "$HOME/.config/foot/foot.ini" ] || [ -L "$HOME/.config/foot/foot.ini" ]; then
          rm -f "$HOME/.config/foot/foot.ini"
          cp -f ${./configs/foot.ini} "$HOME/.config/foot/foot.ini"
          chmod 0644 "$HOME/.config/foot/foot.ini"
        fi
        if [ ! -e "$HOME/.config/starship.toml" ] || [ -L "$HOME/.config/starship.toml" ]; then
          rm -f "$HOME/.config/starship.toml"
          cp -f ${./configs/starship.toml} "$HOME/.config/starship.toml"
          chmod 0644 "$HOME/.config/starship.toml"
        fi
      '';
    })
    {

    programs.bash = lib.mkIf cfg.terminal.enable {
      enable = lib.mkDefault true;
      shellAliases = enyxmaAliases;
    };

    programs.fish = lib.mkIf cfg.terminal.enable {
      enable = lib.mkDefault true;
      shellAliases = enyxmaAliases;
      interactiveShellInit = ''
        set fish_greeting
      '';
    };

    programs.zsh = lib.mkIf cfg.terminal.enable {
      enable = lib.mkDefault true;
      shellAliases = enyxmaAliases;
    };

    programs.starship = lib.mkIf cfg.terminal.enable {
      enable = lib.mkDefault true;
      enableBashIntegration = lib.mkDefault true;
      enableFishIntegration = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
    };

    programs.zoxide = lib.mkIf cfg.terminal.enable {
      enable = lib.mkDefault true;
      enableBashIntegration = lib.mkDefault true;
      enableFishIntegration = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
    };

    home.packages =
      with pkgs; [
        quickshell
        awww
          grim
        slurp
        wl-clipboard
        cliphist
        brightnessctl
        playerctl
        pamixer
        hyprlock
        hypridle
        ddcutil
      ]
      ++ lib.optionals cfg.terminal.enable [
        fastfetch
        starship
        eza
        bat
        fzf
        ripgrep
        fd
        zoxide
        jq
        lazygit
        foot
        kitty
      ];
    }
  ]);
}
