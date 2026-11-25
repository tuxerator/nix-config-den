{ den, ... }: {
  den.aspects.base = {
    includes = [
      den.batteries.hostname
    ];

    nixos = {
      networking = {
        networkmanager = {
          enable = true;
        };
      };
    };

    user = {
      extraGroups = [
        "networkmanagger"
      ];
    };
  };
}
