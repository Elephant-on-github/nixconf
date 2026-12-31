# Host-specific configuration for the default host (VirtualBox VM).
# Generic settings live in modules/common.nix. Disk UUIDs and modules are
# generated per machine by `nixos-generate-config --root /mnt` into
# hardware-configuration.nix — do not copy that file between hosts.
{ config, pkgs, lib, host, ... }:

{
  imports = [ ./hardware-configuration.nix modules/common.nix ];

  # Bootloader (BIOS default for this VM; UEFI hosts should use systemd-boot).
  boot.loader.grub.enable = true;
  boot.loader.grub.device = lib.mkDefault "/dev/sda";
  boot.loader.grub.useOSProber = lib.mkDefault false;

  # Override hostname for this host if desired.
  # networking.hostName = "nixos";
}
