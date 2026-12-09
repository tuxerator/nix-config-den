{ den, lib, ... }: {
  den.aspects.base = {
    nixos =
      { pkgs, ... }:
      {
        fonts.fontconfig = {
          enable = true;
          defaultFonts = {
            monospace = [ "Hack Nerd Font" ];
          };
        };

        environment.systemPackages = [ pkgs.nerd-fonts.hack ];
      };
  };
}
