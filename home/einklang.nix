# Einklang home: minimal. Browser/office are system packages;
# this only carries the shell basics.
{ pkgs, inputs, ... }:

{
  imports = [ inputs.noctalia.homeModules.default ];

  home.username = "tinbell";
  home.homeDirectory = "/home/tinbell";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    alacritty
    fuzzel
    swayidle
    wl-clipboard
    pavucontrol
    playerctl
    brightnessctl
    xwayland-satellite
    libnotify
    eza
  ];

  programs.noctalia = {
    enable = true;
    settings = ../config/noctalia/config.toml;
    customPalettes.NeonMintLime = ../config/noctalia/NeonMintLime.json;
  };

  xdg.configFile = {
    "niri/config.kdl".source = ../config/niri/config.kdl;
    "alacritty/alacritty.toml".source = ../config/alacritty/alacritty.toml;
    "noctalia/wallpaper_light_thema.jpg".source =
      ../assets/wallpaper_light_thema.jpg;
    "noctalia/wallpaper_dark_thema.jpg".source =
      ../assets/wallpaper_dark_thema.jpg;
    "noctalia/icom.webp".source = ../assets/icom.webp;
    "noctalia/icom-dark.webp".source = ../assets/icom-dark.webp;
  };

  programs.bash = {
    enable = true;
    shellAliases = {
      ls = "eza";
      ll = "eza -l";
      la = "eza -la";
    };
  };

  programs.home-manager.enable = true;
}
