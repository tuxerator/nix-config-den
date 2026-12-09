{ den, ... }: {
  den.aspects.base = {
    nixos = {
      services.gnome.gnome-keyring = {
        enable = true;
      };
    };
  };
}
