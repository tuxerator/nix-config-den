{ ... }: {
  den.aspects.desktop = {
    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.kdePackages.gwenview ];
    };
  };
}
