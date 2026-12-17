# System-level desktop: niri compositor + services Noctalia relies on.
# User-level configuration (bar, launcher, keybinds, palette) lives in
# home/tinbell.nix and config/.
{ pkgs, ... }:

{
  # niri scrollable-tiling Wayland compositor.
  # COSMIC (enabled in configuration.nix) stays available as a session.
  programs.niri.enable = true;

  # Polkit agent is spawned from niri's config.kdl; the package just
  # needs to be on PATH.
  environment.systemPackages = with pkgs; [
    polkit_gnome
  ];
  security.polkit.enable = true;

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
