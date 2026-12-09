{ den, ... }: {
  den.aspects.gaming = {
    nixos = { lib, ... }: {
      nixpkgs.config.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "steam"
          "steam-unwrapped"
        ];

      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
      };

      security.rtkit.enable = true;
    };
  };
}
