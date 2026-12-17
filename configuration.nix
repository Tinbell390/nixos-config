# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      # niri + Noctalia desktop (system-level part)
      ./modules/desktop.nix
    ];

  # Nix CLIの機能を有効化
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # Select internationalisation properties.
  i18n.defaultLocale = "ja_JP.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ja_JP.UTF-8";
    LC_IDENTIFICATION = "ja_JP.UTF-8";
    LC_MEASUREMENT = "ja_JP.UTF-8";
    LC_MONETARY = "ja_JP.UTF-8";
    LC_NAME = "ja_JP.UTF-8";
    LC_NUMERIC = "ja_JP.UTF-8";
    LC_PAPER = "ja_JP.UTF-8";
    LC_TELEPHONE = "ja_JP.UTF-8";
    LC_TIME = "ja_JP.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "jp";
    variant = "";
  };

  # Configure keymap in TTY
	console.keyMap = "jp106";

  	i18n.inputMethod = {
		enable = true;
		type = "fcitx5";
		fcitx5={
			waylandFrontend = true;
			addons = with pkgs;[
				fcitx5-mozc
				fcitx5-gtk
        (callPackage ./karukan.nix {})
			];
		};
	};


  # COSMIC Greeter のキーボード配列設定
  environment.etc."cosmic-greeter/xkb_config".text = ''
    (
        rules: "",
        model: "",
        layout: "jp",
        variant: "",
        options: None,
        repeat_delay: 600,
        repeat_rate: 25,
    )
  '';

  # Greeter 起動前に設定ファイルを配置する
  systemd.services.cosmic-greeter-xkb = {
    description = "Set Japanese keyboard layout for COSMIC Greeter";

    wantedBy = [ "greetd.service" ];
    before = [ "greetd.service" ];

    serviceConfig.Type = "oneshot";

    script = ''
      ${pkgs.coreutils}/bin/install \
        -D \
        -o cosmic-greeter \
        -g cosmic-greeter \
        -m 0644 \
        /etc/cosmic-greeter/xkb_config \
        /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp/v1/xkb_config
    '';
  };

  environment.systemPackages = with pkgs; [
    # 基本ツール
    wget
    nano

    # Webブラウザ・コミュニケーション
    google-chrome
    discord
    thunderbird

    # 開発・プログラミング
    vscode
    git
    python3
    uv

    # 文書作成・研究資料管理
    libreoffice
    texliveMedium
    # zotero
    obsidian
    kdePackages.okular

    # 画像・イラスト編集
    inkscape
    krita
    libwacom

  ];



  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."tinbell" = {
    isNormalUser = true;
    description = "Tinbell";
    extraGroups = [ "networkmanager" "wheel" "docker" "i2c" ];
    packages = with pkgs; [];
  };

  # Docker
  virtualisation.docker.enable = true;

  # Steam
  programs.steam.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
  # Enable COSMIC Desktop Enviroment
  services.desktopManager.cosmic.enable = true;
  # Login screen is Noctalia Greeter (modules/desktop.nix);
  # cosmic-greeter is disabled. COSMIC desktop stays as a session.
  services.displayManager.cosmic-greeter.enable = false;
  # XDG Desktop Portal
  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
    ];

    config.cosmic = {
      default = [ "cosmic" "gtk" ];

      # GNOME互換のSettingsを利用する
      "org.freedesktop.impl.portal.Settings" = [ "gnome" ];
    };
  };
    # dconf settings
  programs.dconf = {
    enable = true;

    profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/wm/preferences" = {
            button-layout = ":minimize,maximize,close";
          };
        };
      }
    ];
  };
}
