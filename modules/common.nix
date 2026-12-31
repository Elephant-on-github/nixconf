# Generic NixOS settings shared across all hosts in this flake.
# Host-specific values (disk UUIDs, bootloader device, virtualization flags)
# live in hosts/<host>/configuration.nix and the per-machine
# hardware-configuration.nix produced by `nixos-generate-config`.
{ config, pkgs, lib, host, ... }:

{
  # Bootloader (BIOS default; override per host or enable systemd-boot for UEFI).
  boot.loader.grub.enable = true;
  boot.loader.grub.device = lib.mkDefault "/dev/sda";
  boot.loader.grub.useOSProber = lib.mkDefault false;  # silences harmless os-prober / lsblk noise

  networking.hostName = lib.mkDefault "nixos";
  networking.networkmanager.enable = true;

  # Time zone and locale.
  time.timeZone = lib.mkDefault "Europe/London";
  i18n.defaultLocale = lib.mkDefault "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # GNOME desktop.
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  hardware.graphics.enable = true;
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };
  console.keyMap = "uk";

  # Sound (pipewire).
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Printing and bluetooth.
  services.printing.enable = true;
  hardware.bluetooth.enable = true;

  # VirtualBox guest additions — only valid on VirtualBox hosts.
  virtualisation.virtualbox.guest.enable = lib.mkDefault (host.isVirtualbox or false);

  # User account.
  users.users.eagle = {
    isNormalUser = true;
    description = "eagle";
    extraGroups = [ "networkmanager" "wheel" "video" ];
  };

  # Fonts.
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    dina-font
    proggyfonts
    jetbrains-mono
    nerd-fonts.jetbrains-mono
  ];

  # Workaround for GNOME autologin.
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  programs.firefox.enable = false;
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    micro
    btop
    zoxide
    home-manager
  ];

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  # flakes
  nix.settings.experimental-features = ["nix-command" "flakes"];

  system.stateVersion = "25.05"; # Did you read the comment?
}
