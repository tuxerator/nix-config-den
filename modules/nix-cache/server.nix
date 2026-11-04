# Nix binary cache: the Harmonia server and the nightly auto-build service.
# See plans/nix-cache.md.
#
# Include on the cache host:
#   den.aspects.<cache-host>.includes = [ den.aspects.nix-cache.server ];
#
# The cache host still needs its own hardware config, SSH user and authorized
# keys; those live outside this aspect. Its network hostname must match the
# flake host key so `nixcacheupdate` defaults correctly.
{ den, ... }:
{
  den.aspects.nix-cache.server = {
    includes = [ den.aspects.nix-cache ];

    nixos =
      { host, pkgs, ... }:
      let
        cfg = host.settings.nix-cache;
      in
      {
        services.harmonia = {
          cache = {
            enable = true;
            signKeyPaths = [ cfg.keyPath ];
            settings = {
              bind = "[::]:5000";
              priority = 50;
              workers = 4;
            };
          };

          # Do NOT enable nix.gc.automatic; Harmonia's GC is cache-aware.
          gc = {
            enable = true;
            automatic = true;
            dates = "weekly";
            keepRecent = "7d";
            deleteOlderThan = "30d";
            ensureFree = "20%";
            gcRootsDirs = [ cfg.stateDir ];
          };
        };

        systemd.tmpfiles.rules = [
          "d /var/lib/harmonia 0700 root root -"
        ];

        # Harmonia has no authentication; the network restriction is the
        # security boundary. Do not open 22/5000 globally.
        networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
          22
          5000
        ];
        # optional LAN interface:
        # networking.firewall.interfaces."<lan-if>".allowedTCPPorts = [ 22 5000 ];

        services.openssh.enable = true;
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];

        systemd.services.nix-auto-build = {
          description = "Build all NixOS hosts into Harmonia";
          path = [
            pkgs.nix
            pkgs.git
            pkgs.jq
            pkgs.openssh
            pkgs.coreutils
          ];
          serviceConfig = {
            Type = "oneshot";
            User = "root";
            StateDirectory = "nix-auto-build";
            StateDirectoryMode = "0755";
            TimeoutStartSec = "3d";
            Nice = 10;
          };
          script = ''
            set -euo pipefail
            export NIX_REMOTE=daemon

            state=${cfg.stateDir}
            repo=$state/repo

            if [ ! -d "$repo/.git" ]; then
              git clone --branch ${cfg.branch} ${cfg.repoUrl} "$repo"
            fi

            git -C "$repo" fetch origin ${cfg.branch}
            git -C "$repo" reset --hard origin/${cfg.branch}
            cd "$repo"

            # only nixpkgs is updated
            nix flake update nixpkgs

            rev=$(jq -r '.nodes.nixpkgs.locked.rev' flake.lock)
            test -n "$rev"
            test "$rev" != "null"

            # discover all NixOS hosts in this repo
            hosts=$(nix eval --json .#nixosConfigurations --apply builtins.attrNames | jq -r '.[]')

            # shellcheck disable=SC2086
            for host in $hosts; do
              echo "building $host"
              if nix build ".#nixosConfigurations.$host.config.system.build.toplevel" \
                   --out-link "$state/result-$host" \
                   --print-out-paths; then
                printf '%s\n' "$rev" > "$state/$host.rev.tmp"
                mv "$state/$host.rev.tmp" "$state/$host.rev"
              else
                echo "build failed for $host; keeping previous rev"
              fi
            done
          '';
        };

        systemd.timers.nix-auto-build = {
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "*-*-* 02:00:00";
            RandomizedDelaySec = "1h";
            Persistent = true;
          };
        };
      };
  };
}
