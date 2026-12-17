{
  inputs,
  den,
  pkgs,
  lib,
  ...
}:
{
  flake-file.inputs = {
  };
  # host aspect
  den = {
    aspects.thickPad = {
      # substitute from the nix-cache server
      includes =
        with den.aspects;
        [
          base
          dev
          ai
          desktop
          desktop.hyprland
          desktop.noctalia
          desktop.stylix
          gaming
          gaming.vr
          music
          (facter ./facter.json)
        ]
        ++ [
          den.batteries.user-aspects
        ];

      monitors = [
        {
          monitor = "eDP-1";
          mode = "1920x1080";
          position = "0x0";
          scale = 1;
        }
      ];

      # host NixOS configuration
      nixos =
        { pkgs, ... }:
        {
          imports = [
          ];
          environment.systemPackages = [ pkgs.hello ];

          boot = {
            initrd.availableKernelModules = [
              "nvme"
              "xhci_pci_renesas"
              "xhci_pci"
              "rtsx_pci_sdmmc"
            ];

            kernelParams = [
              "psmouse.synaptics_intertouch=1"
            ];

            loader = {
              efi = {
                canTouchEfiVariables = true;
                efiSysMountPoint = "/boot";
              };

              grub = {
                devices = [ "nodev" ];
                efiSupport = true;
                enable = true;
                enableCryptodisk = true;
              };
            };
          };

          fileSystems."/" = {
            device = "/dev/mapper/enc";
            fsType = "btrfs";
            options = [ "subvol=@" ];
          };

          boot.initrd.luks.devices."enc".device = "/dev/disk/by-uuid/e3fe9472-c873-424b-bacb-654b65688cf4";

          fileSystems."/nix" = {
            device = "/dev/mapper/enc";
            fsType = "btrfs";
            options = [ "subvol=@nix" ];
          };

          fileSystems."/var/log" = {
            device = "/dev/mapper/enc";
            fsType = "btrfs";
            options = [ "subvol=@log" ];
          };

          fileSystems."/home" = {
            device = "/dev/mapper/enc";
            fsType = "btrfs";
            options = [ "subvol=@home" ];
          };

          fileSystems."/swap" = {
            device = "/dev/mapper/enc";
            fsType = "btrfs";
            options = [ "subvol=swap" ];
          };

          fileSystems."/boot" = {
            device = "/dev/disk/by-uuid/0715-FDB5";
            fsType = "vfat";
            options = [
              "fmask=0022"
              "dmask=0022"
            ];
          };

          swapDevices = [ ];
        };

      # host provides default home environment for its users
      provides.to-users = {
        includes = with den.aspects; [
        ];

        homeManager =
          { pkgs, ... }:
          {

            home.packages = [ ];
          };
      };
    };

    hosts.x86_64-linux.thickPad = { };
    hosts.x86_64-linux.thickPad.users.jakob = { };
  };
}
