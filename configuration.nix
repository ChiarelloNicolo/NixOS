{ inputs, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    inputs.home-manager.nixosModules.home-manager
    ./guest.nix
  ];

  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    users.nick = import ./home.nix;
  };

  # Bootloader
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/vda";
  boot.loader.grub.useOSProber = true;

  boot.initrd.luks.devices."luks-e4f966b2-47af-4ab7-a98f-76d530340a20".device =
    "/dev/disk/by-uuid/e4f966b2-47af-4ab7-a98f-76d530340a20";
  # Setup keyfile
  boot.initrd.secrets = {
    "/boot/crypto_keyfile.bin" = null;
  };

  boot.loader.grub.enableCryptodisk = true;

  boot.initrd.luks.devices."luks-3991005b-0771-40be-a245-f6fde4eb9420".keyFile =
    "/boot/crypto_keyfile.bin";
  boot.initrd.luks.devices."luks-e4f966b2-47af-4ab7-a98f-76d530340a20".keyFile =
    "/boot/crypto_keyfile.bin";

  # Networking
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Rome";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "it_IT.UTF-8";
    LC_IDENTIFICATION = "it_IT.UTF-8";
    LC_MEASUREMENT = "it_IT.UTF-8";
    LC_MONETARY = "it_IT.UTF-8";
    LC_NAME = "it_IT.UTF-8";
    LC_NUMERIC = "it_IT.UTF-8";
    LC_PAPER = "it_IT.UTF-8";
    LC_TELEPHONE = "it_IT.UTF-8";
    LC_TIME = "it_IT.UTF-8";
  };

  # Keymap configuration
  services.xserver.xkb.layout = "it";
  console.keyMap = "it";

  # User account
  users.users.nick = {
    isNormalUser = true;
    description = "Nicolò Chiarello";
    extraGroups = [ "networkmanager" "wheel" "pipewire" "video" "audio" ];
    shell = pkgs.zsh;
  };

  # System packages (minimal set - most user packages go in home.nix)
  environment.systemPackages = with pkgs; [
    wget
    nixfmt-rfc101
    nil
  ];

  # Programs and services

  # Shell and terminal
  programs.zsh.enable = true;

  # Display server and window manager
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };
  security.pam.services.hyprlock = {};

  # Audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
  };

  # Services
  guest.enable = true;
  services.openssh.enable = true;
  services.vscode-server.enable = true;

  # Nix configuration
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 20d";
  };

  system.stateVersion = "25.05";
}
