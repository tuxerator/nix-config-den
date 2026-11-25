{ den, ... }: {
  den.aspects.base = {
    homeManager = { pkgs, ... }: {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings = {
          "*" = {
            PasswordAuthentication = "no";
          };
          "192.168.*.*" = {
            HostKeyAlgorithms = "+ssh-rsa";
            PubkeyAcceptedAlgorithms = "+ssh-rsa";
          };
          "2fast2lane.algo.uni-konstanz.de" = {
            User = "sanowski";
            PasswordAuthentication = "yes";
          };
        };
      };
    };
  };
}
