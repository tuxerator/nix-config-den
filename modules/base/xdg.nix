{
  den.aspects.base = {
    homeManager =
      { pkgs, ... }:
      {
        home = {
          preferXdgDirectories = true;
        };

        xdg = {
          autostart.enable = true;
          enable = true;
          mime.enable = true;
          mimeApps.enable = true;

          userDirs = {
            createDirectories = true;
            enable = true;
            publicShare = null;
            setSessionVariables = true;
            templates = null;
          };
        };
      };
  };
}
