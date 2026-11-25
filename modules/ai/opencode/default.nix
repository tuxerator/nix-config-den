{
  den,
  inputs,
  ...
}:
{

  flake-file.inputs = {
    jailed-agents = {
      url = "github:andersonjoseph/jailed-agents";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agent-sandbox = {
      url = "path:/home/jakob/repos/agent-sandbox.nix";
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
        opencode-sandboxed = sbx.mkSandbox {
          pkg = pkgs.opencode;
          binName = "opencode";
          outName = "opencode-sandboxed"; # or whatever alias you'd like
          allowedPackages =
            with pkgs;
            [
              poppler-utils
            ]
            ++ sbx.commonTools;
          # Uncomment to always work in one directory, wherever you launch from:
          # workspaceDir = "$HOME/projects/my-project";
          rwDirs = [
            "$HOME/.config/opencode"
            "$HOME/.local/share/opencode"
            "$HOME/.local/state/opencode"
            "$HOME/.cache/opencode"
          ];
          rwFiles = [ ];
          # For git identity, uncomment to bind your host gitconfig (see README):
          # roFiles = [ "$HOME/.config/git/config" ];
          env = {
            # Pass secrets as shell variable references (e.g. "$TOKEN"), not
            # via builtins.getEnv, so they expand at runtime and stay out of
            # the /nix/store.
          };
          # opencode is multi-provider: keep the domains of the providers you
          # configure, and drop the rest.
        };
      in
      {
        programs.opencode = {
          enable = true;
          package = pkgs.writeShellScriptBin "opencode" ''exec ${lib.getExe opencode-sandboxed} --standalone "$@"'';
          context = ./AGENTS.md;
          settings = {
            default_agent = "plan";
            permissions = [
              {
                action = "external_directory";
                resource = "/tmp/opencode";
                effect = "allow";
              }
              {
                action = "edit";
                resource = "*";
                effect = "ask";
              }
              {
                action = "shell";
                resource = "*";
                effect = "allow";
              }
            ];
          };

          agents = {
            guide = ./agents/guide.md;
          };
        };
      };
  };
}
