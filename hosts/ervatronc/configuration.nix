# ErvaTronc: headless compute helper (i7-10700T, 16GB, 120GB SSD).
# On the lab LAN via a switching hub; no Wi-Fi. DHCP until a static
# address is assigned under lab rules.
{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/portable-hardware.nix
  ];

  nixpkgs.config.allowUnfree = true; # firmware from portable-hardware

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "ErvaTronc";
  networking.useDHCP = true;
  networking.interfaces.eno1.wakeOnLan.enable = true;

  time.timeZone = "Asia/Tokyo";
  i18n.defaultLocale = "ja_JP.UTF-8";

  users.users.tinbell = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" ];
  };

  # Muse access: dedicated account, key-only SSH from iwami segment.
  users.users.muse = {
    isNormalUser = true;
    description = "Muse";
    extraGroups = [ "docker" ];
    hashedPassword = "*";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAID5k38gIrhBZ1PWq8ErE4kyaYqg+KliNSxatuHKNtTnY hatch"
    ];
  };

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
    openFirewall = false;
  };
  # SSH only from iwami's wired address on the lab LAN.
  networking.firewall.extraCommands = ''
    iptables -A nixos-fw -p tcp --dport 22 -s 192.168.1.102 -j nixos-fw-accept
  '';

  virtualisation.docker.enable = true;

  environment.systemPackages = with pkgs; [
    git
    vim
    htop
  ];

  # Keep the small SSD from filling with old generations.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  system.stateVersion = "26.11";
}
