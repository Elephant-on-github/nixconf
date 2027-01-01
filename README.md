# nixconf

My NixOS dotfiles — a single flake managing a GNOME desktop on NixOS unstable,
with Home Manager, Stylix theming, and OpenCode built from source via the official
anomalyco/opencode flake.

## Layout

```
flake.nix                # inputs + nixosConfigurations
flake.lock               # pinned inputs
assets/olympus.png       # wallpaper used by Stylix
modules/common.nix       # settings shared by all hosts
modules/stylix.nix       # wallpaper-derived palette, fonts, opacity
hosts/default/           # one host
  configuration.nix      # host-specific overrides
  hardware-configuration.nix  # generated per machine — do not copy between hosts
  home.nix               # Home Manager config for user `eagle`
.github/workflows/ci.yml # nix flake check + deadnix on every push/PR
```

## Theming

Stylix is enabled system-wide in `modules/stylix.nix` and inherits into Home
Manager automatically. Its base16 palette is generated from `assets/olympus.png`
(no hand-picked `base16Scheme`), skewed dark via `stylix.polarity`. Change the
image or polarity there to re-theme GNOME, GDM, GRUB, WezTerm, GTK/Qt apps and
more in one place. After rebuilding, inspect the generated colors at
`/etc/stylix/palette.html`.

Stylix, `nixpkgs` and `home-manager` all track unstable/rolling branches — update
them together with `nix flake update` to avoid version mismatches.

## Clone onto a fresh install

1. Boot the NixOS installer ISO, partition and mount the target disk:

   ```bash
   mkfs.ext4 -L nixos /dev/sda1      # adapt to your disk
   mkswap -L swap /dev/sda2 && swapon /dev/sda2
   mount /dev/disk/by-label/nixos /mnt
   # UEFI: also mount the ESP at /mnt/boot (or /mnt/boot/efi)
   ```

2. **Generate the hardware config on the target machine** (never copy another
   machine's `hardware-configuration.nix`):

   ```bash
   nixos-generate-config --root /mnt
   ```

3. Clone this flake over `/mnt/etc/nixos`, keeping the generated hardware file:

   ```bash
   mv /mnt/etc/nixos/hardware-configuration.nix /mnt/hardware-configuration.nix
   rm -rf /mnt/etc/nixos
   git clone https://github.com/Elephant-on-github/nixconf.git /mnt/etc/nixos
   mv /mnt/hardware-configuration.nix /mnt/etc/nixos/hosts/default/hardware-configuration.nix
   ```

4. Adjust `hosts/default/configuration.nix` for the target:

   - BIOS: `boot.loader.grub.device = "/dev/nvme0n1";` (or your real disk).
   - UEFI: switch to `boot.loader.systemd-boot.enable = true;` plus
     `boot.loader.efi.canTouchEfiVariables = true;`.
   - On non-VirtualBox hosts, set `host.isVirtualbox = false;` in `flake.nix` (or omit `host` entirely) so VirtualBox guest additions stay disabled.

5. Install:

   ```bash
   nixos-install --flake /mnt/etc/nixos#nixos
   reboot
   ```

   Then set a password and activate Home Manager:

   ```bash
   passwd eagle
   sudo nixos-rebuild switch --flake /etc/nixos#nixos
   ```

`nixos-generate-config` cannot be run from inside a flake evaluation (flakes are
pure and can't inspect live disks), so step 2 is required once per machine.

## Continuous integration

`.github/workflows/ci.yml` runs `NIX_ABORT_ON_WARN=1 nix flake check --no-build --show-trace`
and `deadnix --fail` on every push and pull request, evaluating every host in
the flake and catching unused bindings or deprecated aliases (e.g. `pkgs.system`).
