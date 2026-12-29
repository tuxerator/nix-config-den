{
  den.aspects.base = {
    nixos = {
      system.autoUpgrade = {
        enable = true;
        flake = "github:tuxerator/nix-config-den";
      };
    };
  };
}
