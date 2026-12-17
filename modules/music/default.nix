{ inputs, ... }: {
  flake-file.inputs = {
    musnix = {
      url = "github:musnix/musnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  den.aspects.music = {
    nixos = {
      imports = [ inputs.musnix.nixosModules.musnix ];

      musnix = {
        enable = true;
      };

      services.pipewire.jack.enable = true;
    };

    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        zrythm
      ];
    };

    provides.to-users.user.extraGroups = [ "audio" ];
  };
}
