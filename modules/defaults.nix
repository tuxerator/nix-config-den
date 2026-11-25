{ lib, den, ... }:
{
  # aspect `settings` blocks are structural; see
  # https://den.denful.dev/guides/aspect-settings/
  den.reservedKeys = [ "settings" ];

  # Typed per-host settings tree, mirrored from the aspect tree.
  den.schema.host.imports = [
    {
      options.settings = lib.mkOption {
        type = import ./_settings-type.nix { inherit den lib; };
        default = { };
        description = "Per-aspect typed settings";
      };
    }
  ];

  den.default.nixos.system.stateVersion = "26.05";
  den.default.homeManager = {
    home.stateVersion = "26.05";
    home.backupFileExtension = "old";
  };

  den.default.includes = [ den.batteries.flake-scope ];

  # enable hm by default
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  # User TODO: REMOVE THIS
  den.aspects.tux.nixos = {
    boot.loader.grub.enable = false;
    fileSystems."/".device = "/dev/fake";
    fileSystems."/".fsType = "auto";
  };
}
