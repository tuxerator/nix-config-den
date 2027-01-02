{ ... }: {
  den.aspects.media = {
    nixos = {
      networking.firewall = {
        allowedTCPPorts = [ 3000 ];
        allowedUDPPorts = [
          32410
          32412
          32413
          32414
        ];
      };
    };

    homeManager = {
      programs.mpv = {
        enable = true;
      };
    };
  };
}
