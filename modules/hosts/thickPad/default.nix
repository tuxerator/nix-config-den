{ inputs, den, ... }:
{
  flake-file.inputs = {
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  # host aspect
  den = {
    aspects.thickPad = {
      # substitute from the nix-cache server
      includes = with den.aspects; [
        base
        nix-cache
        sops
        (facter ./facter.json)
      ];

      # host NixOS configuration
      nixos =
        { pkgs, ... }:
        {
          imports = [
          ];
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
