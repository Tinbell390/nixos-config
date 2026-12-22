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

    # File manager extras (Thunar archive plugin uses file-roller)
    file-roller
    zip
    unzip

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
    # COSMIC theme (cosmic-monitor): NeonMintLime written directly
    # into the compiled theme keys the app reads (v2, #RRGGBBAA);
    # light/dark follows Noctalia hooks (CosmicTheme.Mode/is_dark).
    "cosmic/com.system76.CosmicTheme.Light/v2/accent".text = ''
(
    base: "#00FFD5FF",
    hover: "#00E6C0FF",
    pressed: "#00B396FF",
    selected: "#CCFFF2FF",
    selected_text: "#00332BFF",
    focus: "#00FFD5FF",
    divider: "#66FFE0FF",
    on: "#00332BFF",
    disabled: "#00FFD580",
    on_disabled: "#3D5A52FF",
    border: "#00C9A7FF",
    disabled_border: "#00C9A780",
)
    '';
    "cosmic/com.system76.CosmicTheme.Light/v2/background".text = ''
(
    base: "#FFFFFFFF",
    component: (
        base: "#E0FBF3FF",
        hover: "#CCFFF2FF",
        pressed: "#99FFE6FF",
        selected: "#CCFFF2FF",
        selected_text: "#00806BFF",
        focus: "#00806BFF",
        divider: "#66FFE033",
        on: "#0A1F1AFF",
        disabled: "#E0FBF380",
        on_disabled: "#3D5A52A6",
        border: "#66FFE0FF",
        disabled_border: "#66FFE080",
    ),
    divider: "#66FFE0FF",
    on: "#0A1F1AFF",
    small_widget: "#E0FBF340",
)
    '';
    "cosmic/com.system76.CosmicTheme.Dark/v2/accent".text = ''
(
    base: "#9DFF00FF",
    hover: "#B8FF4DFF",
    pressed: "#7ACC00FF",
    selected: "#1E3300FF",
    selected_text: "#9DFF00FF",
    focus: "#9DFF00FF",
    divider: "#4D6600FF",
    on: "#1A3300FF",
    disabled: "#9DFF0080",
    on_disabled: "#B8D98AFF",
    border: "#9DFF00FF",
    disabled_border: "#9DFF0080",
)
    '';
    "cosmic/com.system76.CosmicTheme.Dark/v2/background".text = ''
(
    base: "#000000FF",
    component: (
        base: "#111A05FF",
        hover: "#1E3300FF",
        pressed: "#2E4D00FF",
        selected: "#1E3300FF",
        selected_text: "#9DFF00FF",
        focus: "#9DFF00FF",
        divider: "#4D660033",
        on: "#F2FFE6FF",
        disabled: "#111A0580",
        on_disabled: "#B8D98AA6",
        border: "#4D6600FF",
        disabled_border: "#4D660080",
    ),
    divider: "#4D6600FF",
    on: "#F2FFE6FF",
    small_widget: "#111A0540",
)
    '';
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
      # Office documents open in ONLYOFFICE (migrated from LibreOffice).
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document" =
        "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" =
        "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.openxmlformats-officedocument.presentationml.presentation" =
        "org.onlyoffice.desktopeditors.desktop";
      "application/msword" = "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.ms-excel" = "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.ms-powerpoint" = "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.oasis.opendocument.text" =
        "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.oasis.opendocument.spreadsheet" =
        "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.oasis.opendocument.presentation" =
        "org.onlyoffice.desktopeditors.desktop";
    };
  };

  programs.home-manager.enable = true;

}
