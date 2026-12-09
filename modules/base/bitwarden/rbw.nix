{ den, ... }: {
  den.aspects.base = {
    homeManager = { pkgs, ... }: {
      programs.rbw = {
        enable = true;
        settings = {
          base_url = "https://api.bitwarden.eu/";
          identity_url = "https://identity.bitwarden.eu";
          email = "jakob.sanowski@sanbach.de";
          pinentry = pkgs.pinentry-egui;
          lock_timeout = 7200;
        };
      };
    };
  };
}
