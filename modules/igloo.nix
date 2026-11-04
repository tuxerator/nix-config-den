{ den, ... }:
{
  # host aspect
  den.aspects.igloo = {
    # substitute from the nix-cache server
    includes = [ den.aspects.nix-cache ];

    # host NixOS configuration
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.hello ];
      };

    # host provides default home environment for its users
    provides.to-users.homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.vim ];
      };
  };
}
