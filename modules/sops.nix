# sops-nix secrets.
# See plans/sops-nix.md.
#
# Include on hosts/users that need access to shared secrets:
#   den.aspects.<name>.includes = [ den.aspects.sops ];
{ inputs, den, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.sops = {
    nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];
      sops = {
        defaultSopsFile = inputs.self + "/secrets/secrets.yaml";
        age.keyFile = "/var/lib/sops-nix/key.txt";
        age.generateKey = true;
      };
    };

    homeManager =
      { config, ... }:
      {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];
        sops = {
          defaultSopsFile = inputs.self + "/secrets/secrets.yaml";
          age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
        };
      };
  };
}
