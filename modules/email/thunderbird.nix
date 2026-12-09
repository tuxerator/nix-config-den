{ den, ... }: {
  den.aspects.email = {
    homeManager = {
      programs.thunderbird = {
        enable = true;
        profiles.Default = {
          isDefault = true;
          withExternalGnupg = true;
        };
      };
    };
  };
}
