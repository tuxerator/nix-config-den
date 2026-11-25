{ den, ... }: {
  den.aspects.base = {
    nixos = {
      services.fwupd.enable = true;
    };
  };
}
