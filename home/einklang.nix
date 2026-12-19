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
    file-roller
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

  # MS formats open in ONLYOFFICE (MS-Office-like, for trial);
  # verify the .desktop name after install.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "thunar.desktop";
      "application/pdf" = "brave-browser.desktop";
      "text/html" = "brave-browser.desktop";
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document" =
        "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" =
        "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.openxmlformats-officedocument.presentationml.presentation" =
        "org.onlyoffice.desktopeditors.desktop";
      "application/msword" = "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.ms-excel" = "org.onlyoffice.desktopeditors.desktop";
      "application/vnd.ms-powerpoint" = "org.onlyoffice.desktopeditors.desktop";
    };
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
