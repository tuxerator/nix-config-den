{ den, ... }: {
  den = {
    quirks.monitors = {
      description = "Monitor declarations";
    };

    policies.bind-monitors = { host, ... }: [
      (den.lib.policy.pipe.from "monitors" [ ])
    ];

    schema.host.includes = [ den.policies.bind-monitors ];

    aspects.desktop = { user, ... }: {
      nixos = { pkgs, ... }: {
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
  };
}
