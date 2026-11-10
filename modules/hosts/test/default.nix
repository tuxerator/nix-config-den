{ den, ... }:
{
  den = {
    aspects.test = {
      # substitute from the nix-cache server
      includes = [
      ];

      # host NixOS configuration
      nixos =
        { pkgs, ... }:
        {
          environment.systemPackages = [ pkgs.hello ];
        };

      # host provides default home environment for its users
      provides.to-users = {
        includes = with den.aspects; [
          hyprland
        ];

        homeManager =
          { pkgs, ... }:
          {
            home.packages = [ pkgs.vim ];
          };
      };
    };

    hosts.x86_64-linux.test.users.tux = { };
  };
}
