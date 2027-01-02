{ inputs, den, ... }:
{
  # user aspect
  den.aspects.jakob = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      den.batteries.host-aspects
      (den.batteries.user-shell "fish")
      den.aspects.email
      den.aspects.sops
      den.aspects.dev.unity
      den.aspects.networking.eduvpn
      den.aspects.media
      den.aspects.media.plex
    ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.htop
          pkgs.home-manager
        ];

        accounts.email.accounts = {
          uni = {
            address = "jakob.sanowski@uni-konstanz.de";
            userName = "jakob.sanowski";
            realName = "Jakob Sanowski";
            passwordCommand = "rbw get uni-konstanz.de";
            imap = {
              host = "imap.uni-konstanz.de";
              port = 143;
              tls.useStartTls = true;
            };
            smtp = {
              host = "smtp.uni-konstanz.de";
              port = 587;
              tls.useStartTls = true;
            };
            thunderbird = {
              enable = true;
            };
            aerc = {
              enable = true;
            };
          };

          personal = {
            primary = true;
            address = "jakob.sanowski@sanbach.de";
            userName = "jakob.sanowski@sanbach.de";
            realName = "Jakob Sanowski";
            passwordCommand = "rbw get --folder Email strato.email";
            imap = {
              host = "imap.strato.de";
              port = 993;
              tls = {
                enable = true;
              };
            };
            smtp = {
              host = "smtp.strato.de";
              port = 465;
              tls = {
                enable = true;
              };
            };
            thunderbird = {
              enable = true;
            };
            aerc = {
              enable = true;
            };
          };
        };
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
