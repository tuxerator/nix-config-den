{ inputs, den, ... }:
{
  # host aspect
  den.aspects.igloo = {
    # substitute from the nix-cache server
    includes = [
      den.aspects.nix-cache
      den.aspects.sops
    ];

    # host NixOS configuration
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.hello ];

        sops.secrets.example_key = {
          sopsFile = inputs.self + "/secrets/hosts/igloo.yaml";
        };
      };

    # host provides default home environment for its users
    provides.to-users.homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.vim ];
      };
  };
}
