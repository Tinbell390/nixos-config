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
    # Appearance comes from the shell via greeter sync
    # ([shell.greeter_sync] auto_sync in config/noctalia/config.toml).
    # A declarative palette/wallpaper here would win over the synced
    # values and pin the login screen to one theme, so only the
    # scheme is declared.
    settings.appearance.scheme = "Synced";
  };

  # Allow tinbell to sync the greeter appearance without a password
  # prompt (otherwise every auto-sync asks for admin approval).
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.noctalia.greeter.sync-appearance" &&
          subject.user == "tinbell") {
        return polkit.Result.YES;
      }
    });
  '';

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
