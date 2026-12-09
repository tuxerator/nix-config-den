{ den, inputs, ... }: {
  flake-file.inputs = {
    agent-sandbox = {
      url = "github:archie-judd/agent-sandbox.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  den.aspects.ai = {
    homeManager =
      {
        pkgs,
        lib,
        ...
      }:
      let
        agent-sandbox = inputs.agent-sandbox;
        sbx = agent-sandbox.lib.${pkgs.stdenv.hostPlatform.system};
        vibe-sandboxed = sbx.mkSandbox {
          pkg = pkgs.mistral-vibe;
          binName = "vibe";
          outName = "vibe"; # or whatever alias you'd like
          allowedPackages =
            with pkgs;
            [
              poppler-utils
              nix-ld
            ]
            ++ sbx.commonTools;
          # Uncomment to always work in one directory, wherever you launch from:
          # workspaceDir = "$HOME/projects/my-project";
          rwDirs = [
            "$HOME/.vibe"
            "$HOME/.config/opencode"
            "$HOME/.local/share/opencode"
            "$HOME/.local/state/opencode"
            "$HOME/.cache/opencode"
          ];
          rwFiles = [ ];
          # For git identity, uncomment to bind your host gitconfig (see README):
          # roFiles = [ "$HOME/.config/git/config" ];
          roFiles = [
            "/lib64/ld-linux-x86-64.so.2"
          ];
          env = {
            # Pass secrets as shell variable references (e.g. "$TOKEN"), not
            # via builtins.getEnv, so they expand at runtime and stay out of
            # the /nix/store.
            NIX_LD = "${pkgs.stdenv.cc.bintools.dynamicLinker}";
          };

          allowedHostPorts = [
          ];
        };
      in
      {
        programs.mistral-vibe = {
          enable = true;
          package = vibe-sandboxed;
          settings = {
            theme = "auto";
            default_agent = "guide";

            models = [
              {
                name = "ministral-8b-latest";
                provider = "mistral";
                alias = "classifier";
              }
            ];

            utility_models = {
              smart_approve = "classifier";
            };

            tools = {
              edit = {
                permission = "ask";
              };
            };
          };
        };
      };
  };
}
