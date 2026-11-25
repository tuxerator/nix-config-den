{ den, ... }: {
  den.aspects.dev = {
    homeManager = {
      programs.direnv = {
        enable = true;
        enableZshIntegration = true;
        enableFishIntegration = true;
        nix-direnv.enable = true;
      };
    };
  };
}
