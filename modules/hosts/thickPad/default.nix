{ inputs, den, ... }:
{
  # host aspect
  den = {
    aspects.thickPad = {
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

          sops.secrets.example_key = { host, ... }: {
            sopsFile = inputs.self + "/secrets/hosts/${host.hostName}.yaml";
          };
        };

      # host provides default home environment for its users
      provides.to-users.homeManager =
        { pkgs, ... }:
        {
          home.packages = [ pkgs.vim ];
        };
    };

    hosts.x86_64-linux.thickPad.users.jakob = { };
  };
}
