# Nix binary cache: client side and the `nixcacheupdate` script.
# See plans/nix-cache.md.
#
# Include on every host that should substitute from the cache:
#   den.aspects.<host>.includes = [ den.aspects.nix-cache ];
{ lib, ... }:
{
  den.aspects.nix-cache = {
    settings = {
      url = lib.mkOption {
        type = lib.types.str;
        default = "http://nix-cache.local:5000";
        description = "Base URL of the Harmonia cache.";
      };
      publicKey = lib.mkOption {
        type = lib.types.str;
        default = "nix-cache.local-1:REPLACE_ME=";
        description = "Public signing key trusted by clients.";
      };
      sshTarget = lib.mkOption {
        type = lib.types.str;
        default = "builder@nix-cache.local";
        description = "SSH target of the cache host used by nixcacheupdate.";
      };
      stateDir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/nix-auto-build";
        description = "Auto-build state directory on the cache host.";
      };
      repoUrl = lib.mkOption {
        type = lib.types.str;
        default = "https://example.invalid/you/nix-config-den.git";
        description = "Git URL the cache host clones.";
      };
      branch = lib.mkOption {
        type = lib.types.str;
        default = "main";
        description = "Git branch the cache host follows.";
      };
      keyPath = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/harmonia/cache-priv-key.pem";
        description = "Harmonia private signing key path on the cache host.";
      };
    };

    nixos =
      { host, pkgs, ... }:
      let
        cfg = host.settings.nix-cache;
      in
      {
        environment.systemPackages = [
          (pkgs.writeShellApplication {
            name = "nixcacheupdate";
            runtimeInputs = [
              pkgs.coreutils
              pkgs.openssh
              pkgs.hostname
            ];
            text = ''
              host="''${NIX_CACHE_HOST:-$(hostname -s)}"
              ssh_target="''${NIX_CACHE_SSH:-${cfg.sshTarget}}"
              no_cache=0
              action=""
              extra=()

              usage() {
                cat <<'EOF'
              usage: nixcacheupdate [ACTION] [--host HOST] [--no-cache]

                ACTION          nixos-rebuild action (default: switch)
                --host HOST     host to rebuild (default: $NIX_CACHE_HOST or hostname)
                --no-cache      skip the cache rev and rebuild normally
              EOF
              }

              while [ $# -gt 0 ]; do
                case "$1" in
                  -h|--help)
                    usage
                    exit 0
                    ;;
                  --host)
                    if [ $# -lt 2 ]; then
                      echo "nixcacheupdate: --host needs a value" >&2
                      exit 2
                    fi
                    host="$2"
                    shift 2
                    ;;
                  --no-cache)
                    no_cache=1
                    shift
                    ;;
                  *)
                    if [ -z "$action" ]; then
                      action="$1"
                    else
                      extra+=("$1")
                    fi
                    shift
                    ;;
                esac
              done

              action="''${action:-switch}"

              rebuild=(sudo nixos-rebuild "$action" --flake ".#$host")

              if [ "$no_cache" -eq 0 ]; then
                if ! rev=$(ssh -o BatchMode=yes -o ConnectTimeout=10 "$ssh_target" \
                     "cat ${cfg.stateDir}/$host.rev" 2>/dev/null); then
                  echo "nixcacheupdate: cannot reach cache host $ssh_target" >&2
                  echo "nixcacheupdate: rerun with --no-cache to rebuild without it." >&2
                  exit 1
                fi

                if [ -z "$rev" ] || [ "$rev" = "null" ]; then
                  echo "nixcacheupdate: empty rev for host '$host' on $ssh_target" >&2
                  echo "nixcacheupdate: has the cache server built this host yet?" >&2
                  exit 1
                fi

                rebuild+=(--override-input nixpkgs "github:NixOS/nixpkgs/$rev")
              fi

              exec "''${rebuild[@]}" "''${extra[@]}"
            '';
          })
        ];

        nix.settings = {
          # mkAfter keeps cache.nixos.org as a fallback.
          substituters = lib.mkAfter [ host.settings.nix-cache.url ];
          trusted-public-keys = lib.mkAfter [ host.settings.nix-cache.publicKey ];
        };
      };
  };
}
