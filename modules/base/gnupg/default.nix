{ den, ... }:
{
  den.aspects.base = {
    homeManager = { pkgs, ... }: {
      programs.gpg = {
        enable = true;
        scdaemonSettings = {
          disable-ccid = true;
        };
        publicKeys = [ { source = ./public-key.txt; } ];
      };
      services.gpg-agent = {
        enable = true;
        enableSshSupport = true;
        enableZshIntegration = true;
        pinentry.package = pkgs.pinentry-gnome3;
        sshKeys = [ "3D475BD5F4B075F6768668673F260DC036A49992" ];
      };
    };

    nixos = { pkgs, ... }: {
      services.udev.packages = [ pkgs.yubikey-personalization ];
    };
  };
}
