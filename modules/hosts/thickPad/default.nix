{
  inputs,
  den,
  lib,
  ...
}:
{
  flake-file.inputs = {
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  # host aspect
  den = {
    aspects.thickPad = {
      # substitute from the nix-cache server
      includes = with den.aspects; [
        base
        nix-cache
        sops
        dev
        desktop
        desktop.hyprland
        (facter ./facter.json)
      ];

      # host NixOS configuration
      nixos =
        { pkgs, ... }:
        {
          imports = [
          ];
          environment.systemPackages = [ pkgs.hello ];

          sops.secrets.example_key = {
            sopsFile = inputs.self + "/secrets/hosts/thickPad.yaml";
          };

          boot = {
            initrd.availableKernelModules = [
              "nvme"
              "xhci_pci_renesas"
              "xhci_pci"
              "rtsx_pci_sdmmc"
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

    hosts.x86_64-linux.thickPad.users.jakob = { };
  };
}
