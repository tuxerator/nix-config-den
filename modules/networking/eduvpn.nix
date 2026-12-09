{ den, ... }: {
  den.aspects.networking.eduvpn = {
    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.eduvpn-client ];
    };
  };
}
