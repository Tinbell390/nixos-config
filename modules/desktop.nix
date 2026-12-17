# System-level desktop: niri compositor + services Noctalia relies on.
# User-level configuration (bar, launcher, keybinds, palette) lives in
# home/tinbell.nix and config/.
{ pkgs, ... }:

{
  # niri scrollable-tiling Wayland compositor.
  # COSMIC (enabled in configuration.nix) stays available as a session.
  programs.niri.enable = true;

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

  # Services Noctalia uses for network / bluetooth / power widgets.
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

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
