# Home Manager configuration for tinbell.
# The niri + Noctalia desktop ported from the iwami (Ubuntu) testbed.
# Raw config files live in ../config/ and are linked as-is so they stay
# editable as plain text; Nix only places them.
{ inputs, pkgs, ... }:

{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  home.username = "tinbell";
  home.homeDirectory = "/home/tinbell";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    # Terminal
    alacritty
    tmux

    # Launcher / shell helpers
    fuzzel
    swayidle
    grim
    slurp
    wl-clipboard
    pavucontrol
    playerctl # media keys in config/niri/config.kdl
    brightnessctl # brightness keys (internal backlight)
    ddcutil # brightness keys (external monitor, DDC/CI)
    xwayland-satellite # X11 apps under niri
    libnotify # notify-send, used by copy-path.sh

    # File manager extras
    file-roller

    # System monitor
    cosmic-monitor

    # Modern CLI tools
    eza
    tealdeer
    shfmt
  ];

  # Noctalia desktop shell: declarative config + NeonMintLime palette.
  # GUI/IPC changes are stored separately in
  # ~/.local/state/noctalia/settings.toml and override this.
  programs.noctalia = {
    enable = true;
    settings = ../config/noctalia/config.toml;
    customPalettes = {
      NeonMintLime = ../config/noctalia/NeonMintLime.json;
    };
  };

  # Session/power icon shown in the bar (widget.session custom_image).
  home.file.".config/noctalia/icom.webp".source = ../assets/icom.webp;
  home.file.".config/noctalia/icom-dark.webp".source = ../assets/icom-dark.webp;
  home.file.".config/noctalia/wallpaper_light_thema.jpg".source = ../assets/wallpaper_light_thema.jpg;
  home.file.".config/noctalia/wallpaper_dark_thema.jpg".source = ../assets/wallpaper_dark_thema.jpg;

  xdg.configFile = {
    # COSMIC theme (cosmic-monitor): NeonMintLime via builder keys;
    # light/dark follows Noctalia hooks (CosmicTheme.Mode/is_dark).
    "cosmic/com.system76.CosmicTheme.Light.Builder/v1/accent".text =
      "Some((red: 0.0, green: 1.0, blue: 0.835))";
    "cosmic/com.system76.CosmicTheme.Light.Builder/v1/bg_color".text =
      "Some((red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0))";
    "cosmic/com.system76.CosmicTheme.Light.Builder/v1/primary_container_bg".text =
      "Some((red: 0.878, green: 0.984, blue: 0.953, alpha: 1.0))";
    "cosmic/com.system76.CosmicTheme.Light.Builder/v1/secondary_container_bg".text =
      "Some((red: 0.8, green: 1.0, blue: 0.949, alpha: 1.0))";
    "cosmic/com.system76.CosmicTheme.Light.Builder/v1/neutral_tint".text =
      "Some((red: 0.0, green: 0.5, blue: 0.42))";
    "cosmic/com.system76.CosmicTheme.Dark.Builder/v1/accent".text =
      "Some((red: 0.616, green: 1.0, blue: 0.0))";
    "cosmic/com.system76.CosmicTheme.Dark.Builder/v1/bg_color".text =
      "Some((red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0))";
    "cosmic/com.system76.CosmicTheme.Dark.Builder/v1/primary_container_bg".text =
      "Some((red: 0.067, green: 0.102, blue: 0.02, alpha: 1.0))";
    "cosmic/com.system76.CosmicTheme.Dark.Builder/v1/secondary_container_bg".text =
      "Some((red: 0.118, green: 0.2, blue: 0.0, alpha: 1.0))";
    "cosmic/com.system76.CosmicTheme.Dark.Builder/v1/neutral_tint".text =
      "Some((red: 0.4, green: 0.6, blue: 0.0))";
    "niri/config.kdl".source = ../config/niri/config.kdl;
    "alacritty/alacritty.toml".source = ../config/alacritty/alacritty.toml;
    "fuzzel/fuzzel.ini".source = ../config/fuzzel/fuzzel.ini;
    "tmux/tmux.conf".source = ../config/tmux/tmux.conf;
    "gtk-3.0/gtk.css".source = ../config/gtk-3.0/gtk.css;
    "Thunar/uca.xml".source = ../config/Thunar/uca.xml;
  };

  # Thunar custom action "パスをコピー" (config/Thunar/uca.xml).
  home.file.".local/bin/copy-path.sh" = {
    executable = true;
    text = ''
      #!/bin/sh
      printf '%s' "$1" | wl-copy
      notify-send "パスをコピーしました" "$1" 2>/dev/null || true
    '';
  };

  # DVI thumbnails disabled: evince-thumbnailer runaway on thesis DVI.
  home.file.".local/share/thumbnailers/evince.thumbnailer".source =
    ../config/evince.thumbnailer;

  programs.bash = {
    enable = true;
    shellAliases = {
      ls = "eza --icons=auto --group-directories-first";
      ll = "eza -l --icons=auto --group-directories-first --git";
      la = "eza -la --icons=auto --group-directories-first --git";
      lt = "eza --tree --level=2 --icons=auto --group-directories-first";
    };
  };

  # Thunar as the default file manager.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "thunar.desktop";
    };
  };

  programs.home-manager.enable = true;

}
