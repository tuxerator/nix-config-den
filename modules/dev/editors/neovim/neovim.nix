{ den, ... }: {
  den.aspects.dev = {
    homeManager =
      { pkgs, ... }:
      {
        programs.neovim = {
          enable = true;
          defaultEditor = true;
          vimAlias = true;
          coc.enable = false;

          initLua = ''
            require("config.lazy")
          '';

          extraPackages = with pkgs; [
            gcc
            gnumake
            ripgrep
            nixfmt
            nixd
            lazygit
            tree-sitter
            lua-language-server
            stylua
            fzf
          ];
        };

        home.file."./.config/nvim/" = {
          source = ./lazy;
          recursive = true;
        };

        # Treesitter is configured as a locally developed module in lazy.nvim
        # we hardcode a symlink here so that we can refer to it in our lazy config
        # home.file."./.local/share/nvim/nix/nvim-treesitter/" = {
        #   recursive = true;
        #   source = treesitterWithGrammars;
        # };
      };
  };
}
