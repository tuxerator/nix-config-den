{ den, inputs, ... }: {
  flake-file.inputs = {
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  den.aspects.desktop.stylix = { inputs, ... }: {

    nixos = { pkgs, ... }: {
      imports = [ inputs.stylix.nixosModules.stylix ];
      stylix = {
        enable = true;
        polarity = "dark";
        base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
        cursor = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Ice";
          size = 28;
        };
        icons = {
          enable = true;
          package = pkgs.papirus-icon-theme;
          light = "Papirus-Light";
          dark = "Papirus-Dark";
        };
        fonts = {
          serif = {
            package = pkgs.dejavu_fonts;
            name = "DejaVu Serif";
          };

          sansSerif = {
            package = pkgs.dejavu_fonts;
            name = "DejaVu Sans";
          };

          monospace = {
            package = pkgs.nerd-fonts.hack;
            name = "Hack Nerd Font";
          };

          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
        };

        opacity = {
          terminal = 0.7;
        };
      };
    };

    homeManager = {
      stylix = {
        image = ./Wallpaper/paul-nong-mononoke-50-percent.jpg;
        opacity = {
          terminal = 0.7;
        };
        targets = {
          neovim = {
            enable = false;
            transparentBackground = {
              main = true;
              numberLine = true;
              signColumn = true;
            };
          };
        };
      };
    };
  };
}
