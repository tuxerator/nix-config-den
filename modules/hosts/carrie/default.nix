{
  den,
  lib,
  ...
}:
{
  flake-file.inputs = {
  };
  # host aspect
  den = {
    aspects.carrie = {
      # substitute from the nix-cache server
      includes =
        with den.aspects;
        [
          base
          dev
          sops
          ai
          desktop
          desktop.hyprland
          desktop.noctalia
          desktop.stylix
          gaming
          (facter ./facter.json)
        ]
        ++ [
          den.batteries.user-aspects
        ];

      monitors = [
      ];

      # host NixOS configuration
      nixos =
        { pkgs, ... }:
        {
          imports = [
          ];

          sops.secrets.hello = { };

          nixpkgs.config.allowUnfreePackages = [
            "nvidia-x11"
            "nvidia-settings"
          ];

          boot = {
            kernelPackages = pkgs.linuxPackages_latest;
            initrd.availableKernelModules = [
              "nvme"
              "xhci_pci"
              "ahci"
              "usbhid"
            ];
            kernelModules = [ "kvm-amd" ];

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

          hardware.nvidia = {
            open = true;
            modesetting.enable = true;
            nvidiaSettings = true;
          };

          services.xserver.videoDrivers = [ "nvidia" ];

          hardware.facter.detected.boot.graphics.kernelModules = lib.mkForce [ ];

          fileSystems."/" = {
            device = "/dev/disk/by-uuid/4b527fdb-103a-4632-baa4-4e7f6d42ef76";
            fsType = "btrfs";
            options = [ "subvol=root" ];
          };

          fileSystems."/nix" = {
            device = "/dev/disk/by-uuid/4b527fdb-103a-4632-baa4-4e7f6d42ef76";
            fsType = "btrfs";
            options = [ "subvol=nix" ];
          };

          fileSystems."/home" = {
            device = "/dev/disk/by-uuid/4b527fdb-103a-4632-baa4-4e7f6d42ef76";
            fsType = "btrfs";
            options = [ "subvol=home" ];
          };

          fileSystems."/boot" = {
            device = "/dev/disk/by-uuid/BDE0-211E";
            fsType = "vfat";
            options = [
              "fmask=0077"
              "dmask=0077"
            ];
          };

          fileSystems."/swap" = {
            device = "/dev/disk/by-uuid/4b527fdb-103a-4632-baa4-4e7f6d42ef76";
            fsType = "btrfs";
            options = [ "subvol=swap" ];
          };

          fileSystems."/media/little-one" = {
            device = "/dev/disk/by-uuid/0d7599ec-428b-4b0b-9f22-1fccd9feed17";
            fsType = "ext4";
          };

          swapDevices = [ { device = "/swap/swapfile"; } ];

          networking.useDHCP = lib.mkDefault true;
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

    hosts.x86_64-linux.carrie = { };
    hosts.x86_64-linux.carrie.users.jakob = { };
  };
}
