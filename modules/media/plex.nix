{ ... }: {
  den.aspects.media.plex = {
    homeManager = { pkgs, lib, ... }: {
      services.plex-mpv-shim.enable = true;
    };
  };
}
