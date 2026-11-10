{ den, ... }: {
  den.aspects.desktop = {
    nixos = { user, pkgs, ... }: {
      services.displayManager.noctalia-greeter = {
        enable = true;
        passwordlessSyncUsers = [ "${user.userName}" ];
        settings = {
          cursor.size = 24;
          keyboard = {
            layout = "us";
            variant = "alt-intl";
          };
          idle.timeout = 300;
        };
        cursorTheme = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Ice";
        };
      };

      environment.systemPackages = with pkgs; [
        kitty
      ];
    };
  };
}
