# System-level desktop: niri compositor + services Noctalia relies on.
# User-level configuration (bar, launcher, keybinds, palette) lives in
# home/tinbell.nix and config/.
{ pkgs, ... }:

{
  # niri scrollable-tiling Wayland compositor.
  programs.niri.enable = true;

  # Default to the niri session at the greeter.
  services.displayManager.defaultSession = "niri";

  # Noctalia Greeter (greetd) as the login screen. The nixpkgs
  # module enables greetd, polkit and
  # AccountsService and configures the greeter session.
  services.displayManager.noctalia-greeter = {
    enable = true;
    # NeonMintLime light palette, matching the shell theme.
    settings.appearance = {
      scheme = "Synced";
      theme_mode = "light";
      wallpaper = {
        path = "${../assets/wallpaper_light_thema.jpg}";
        fill_mode = "crop";
        fill_color = "#ffffff";
      };
      palette = {
        primary = "#00ffd5";
        on_primary = "#00332b";
        secondary = "#00806b";
        on_secondary = "#ffffff";
        tertiary = "#00c9a7";
        on_tertiary = "#00332b";
        error = "#d92638";
        on_error = "#ffffff";
        surface = "#ffffff";
        on_surface = "#0a1f1a";
        surface_variant = "#e0fbf3";
        on_surface_variant = "#3d5a52";
        outline = "#66ffe0";
        outline_variant = "#66ffe0";
        shadow = "#0a1f1a";
        hover = "#ccfff2";
        on_hover = "#0a1f1a";
      };
    };
  };

  # Polkit authentication agent. On NixOS the binary lives in libexec,
  # not on PATH, so niri's config.kdl cannot spawn it by name; run it as
  # a systemd user service instead.
  security.polkit.enable = true;
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # Electron/Chromium apps (VS Code, Discord, Chrome) need this for
  # native Wayland + IME under niri.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Portal routing for the niri session. configuration.nix only defines
  # routing; without this, the GNOME portal FileChooser
  # tries to launch Nautilus, which is not installed.
  xdg.portal = {
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.niri = {
      default = [
        "gnome"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      "org.freedesktop.impl.portal.Settings" = [ "gnome" ];
    };
  };

  # Services Noctalia uses for network / bluetooth / power widgets.
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Audio (previously pulled in by COSMIC): PipeWire + WirePlumber,
  # needed for wpctl volume keys and Noctalia's volume widget.
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # External monitor brightness via DDC/CI (ddcutil). Needs the i2c
  # group on the user (configuration.nix) and a re-login.
  hardware.i2c.enable = true;

  # Fonts used by the desktop configs.
  fonts.packages = with pkgs; [
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    ubuntu-sans
    ubuntu-sans-mono
  ];

  # Thunar needs these for trash, mounts and thumbnails.
  services.gvfs.enable = true;
  services.tumbler.enable = true;
  programs.thunar = {
    enable = true;
    plugins = with pkgs.xfce; [
      thunar-archive-plugin
      thunar-media-tags-plugin
      thunar-volman
    ];
  };
  programs.xfconf.enable = true;
}
