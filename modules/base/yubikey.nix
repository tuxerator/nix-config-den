{
  den.aspects.base = { host, ... }: {
    nixos = { pkgs, lib, ... }: {
      environment.systemPackages = with pkgs; [
        age-plugin-yubikey
      ];

      services.pcscd.enable = true;
    };
  };
}
