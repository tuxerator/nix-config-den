{ inputs, den, ... }:
{
  # user aspect
  den.aspects.jakob = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      den.batteries.host-aspects
      (den.batteries.user-shell "fish")
      den.aspects.sops
    ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.htop
          pkgs.home-manager
        ];
      };

    meta = {
      identity = {
        fullName = "Jakob Sanowski";
        email = "jakob.sanowski@sanbach.de";
      };
    };

    # user can provide NixOS configurations
    # to any host it is included on
    provides.to-hosts.nixos = { pkgs, ... }: { };
  };

  den.homes.x86_64-linux.jakob = { };
}
