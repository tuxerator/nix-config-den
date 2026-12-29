{ den, inputs, ... }:
{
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

          allowedHostPorts = [ ];
        };
      in
      {
        programs.mistral-vibe = {
          enable = true;
          package = vibe-sandboxed;
          settings = {
            theme = "auto";
            default_agent = "guide";
            # Pin every session to the "ask" policy so smart-approve can never
            # remap tools.edit's "ask" to "classify" and auto-approve edits.
            default_approval_policy = "ask";
            enable_telemetry = false;
            enable_auto_update = false;

            models = [
              {
                name = "ministral-8b-latest";
                provider = "mistral";
                alias = "classifier";
              }
              {
                name = "mistral-5-nano";
                provider = "mistral";
                thinking = "medium";
              }
              {
                name = "mistral-5-flash";
                provider = "mistral";
                thinking = "high";
              }
            ];

            utility_models = {
              smart_approve = "classifier";
            };

            tools = {
              read_file = {
                permission = "always";
              };
              edit = {
                permission = "ask";
                # File-tool allowlist takes path globs and is checked before
                # the workdir boundary, so edits under /tmp need no prompt.
                allowlist = [ "/tmp/*" ];
              };
              write_file = {
                allowlist = [ "/tmp/*" ];
              };
              bash = {
                permission = "always";
                allowlist_extra = [ "/tmp/*" ];
                # "always" still runs the per-call resolver (denylist wins),
                # so this allows bash generally but denies FS-destructive
                # commands. denylist replaces the default list, so the
                # default interactive/debugger entries are kept here too.
                sensitive_patterns = [
                  "rm"
                  "rmdir"
                  "mv"
                  "cp"
                  "truncate"
                  "shred"
                  "dd"
                  "chmod"
                  "chown"
                  "tee"
                  "gdb"
                  "pdb"
                  "passwd"
                  "nano"
                  "vim"
                  "vi"
                  "emacs"
                  "bash -i"
                  "sh -i"
                  "zsh -i"
                  "fish -i"
                  "dash -i"
                  "screen"
                  "tmux"
                  "sudo"
                ];
              };

              connector_web_search_web_search = {
                permission = "always";
              };
              connector_web_search_open_url = {
                permission = "always";
              };
            };

          };
        };

        home.file = {
          ".vibe/AGENTS.md".source = ./AGENTS.md;
          ".vibe/agents".source = ./agents;
          ".vibe/skills".source = ../skills;
        };
      };
  };
}
