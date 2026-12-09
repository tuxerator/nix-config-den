{ ... }:
{
  den.aspects.base = {
    nixos = {
      programs = {
        nh = {
          clean = {
            enable = true;
            extraArgs = "--keep 2";
          };

          enable = true;
        };
      };
    };
  };
}
