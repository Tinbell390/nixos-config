# Sofya: home PC (Ryzen 7 8700G, RX 9060 XT 16GB, RAM 32GB).
# Desktop + local LLM inference.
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

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.graphics.enable = true;

  networking.hostName = "Sofya";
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
        (callPackage ../../karukan.nix { })
      ];
    };
  };

  users.users.tinbell = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "i2c"
    ];
  };

  virtualisation.docker.enable = true;

  # Local LLM inference on the RX 9060 XT (gfx1200, native ROCm support).
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "16384";
    };
  };

  environment.systemPackages = with pkgs; [
    brave
    onlyoffice-desktopeditors
    git
    vim
    # Rust development
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
    gcc
    pkg-config
    vscode
    obsidian
  ];

  system.stateVersion = "26.11";
}
