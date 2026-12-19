# Einklang: dynabook REGZA PC D714/T7KW (2013, Core i7-4700MQ, 8GB).
# Minimal install: browser + office suite only.
{ pkgs, ... }:

{
  imports = [
    # Machine-local, generated on the target (gitignored).
    ./hardware-configuration.nix
    # niri + Noctalia desktop (system-level part), shared with WindArc.
    ../../modules/desktop.nix
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Wi-Fi firmware + microcode for the 2013 hardware.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;

  # 8GB + HDD: zram avoids falling into slow disk swap.
  zramSwap.enable = true;

  # Printing (CUPS + mDNS discovery).
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  networking.hostName = "Einklang";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Tokyo";
  i18n.defaultLocale = "ja_JP.UTF-8";
  services.xserver.xkb.layout = "jp";
  console.keyMap = "jp106";

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        fcitx5-mozc
        fcitx5-gtk
        (callPackage ../../karukan.nix {})
      ];
    };
  };

  users.users.tinbell = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "i2c"
    ];
  };

  # Browser + office suite only.
  environment.systemPackages = with pkgs; [
    brave
    libreoffice
    onlyoffice-desktopeditors
  ];

  system.stateVersion = "26.11";
}
