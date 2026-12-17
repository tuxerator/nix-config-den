{ den, ... }: {
  den.aspects.gaming = {
    nixos = { lib, pkgs, ... }: {
      nixpkgs.config.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "steam"
          "steam-unwrapped"
        ];

      programs.steam = {
        enable = true;
        package = pkgs.steam.override {
          buildFHSEnv = (
            args:
            (
              (pkgs.buildFHSEnv.override {
              })
                (
                  args
                  // {
                    extraBwrapArgs = (args.extraBwrapArgs or [ ]) ++ [ "--not-a-security-boundary" ];
                  }
                )
            )
          );
        };
        extraPackages = with pkgs; [
          fontconfig
        ];
        remotePlay.openFirewall = true;
      };

      networking.firewall.allowedTCPPorts = [
        27036
        27037
      ];
      networking.firewall.allowedUDPPorts = [
        27031
        27036
        10400
        10405
      ];
      security.rtkit.enable = true;
    };
  };
}
