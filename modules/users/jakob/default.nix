{ inputs, den, ... }:
{
  # user aspect
  den.aspects.jakob = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      (den.batteries.user-shell "fish")
      den.aspects.sops
    ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.htop ];

        sops.secrets.example_key = { user, ... }: {
          sopsFile = inputs.self + "/secrets/users/${user.userName}.yaml";
        };
      };

    # user can provide NixOS configurations
    # to any host it is included on
    provides.to-hosts.nixos = { pkgs, ... }: { };
  };
}
