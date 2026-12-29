{ ... }:
{
  den.aspects.base = {
    nixos = {
      programs = {
        nh = {
          enable = true;
          flake = "github:tuxerator/nix-config-den";
          clean = {
            enable = true;
            extraArgs = "--keep 2";
          };

        };
      };
    };
  };
}
