{ den, ... }: {
  den.aspects.dev = {
    homeManager =
      { user, ... }:
      let
        identity = den.aspects.${user.name}.meta.identity;
      in
      {

        programs.git = {
          enable = true;
          settings = {
            user = {
              email = identity.email;
              name = identity.fullName;
            };

            init = {
              defaultBranch = "main";
            };

            pull = {
              rebase = true;
            };
          };
          signing = {
            signByDefault = true;
            key = null;
          };
          lfs.enable = true;
        };
      };
  };
}
