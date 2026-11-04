# Nix cache build server

## Locked decisions

- `nixpkgs` input switches to GitHub.
- Nightly update is `nix flake update nixpkgs` only.
- Harmonia binary cache.
- Cache access restricted to LAN/Tailscale.
- No `hosts.nix` changes.
- Auto-build discovers and builds every NixOS host in the cloned repo.
- New modules under `modules/nix-cache/` exposing aspects to include in host configs.

## Files

```text
modules/
  dendritic.nix          # edit: nixpkgs GitHub URL
  nix-cache/client.nix   # new: client aspect, settings, nixcacheupdate script
  nix-cache/server.nix   # new: server aspect
```

No host declarations, no freeform host metadata. Both files are auto-imported.

## 1. `modules/dendritic.nix`

`flake-file.inputs.nixpkgs.url` is already set to:

```nix
flake-file.inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
```

After changing inputs, regenerate the flake and check it:

```bash
nix run .#write-flake
nix flake check
```

Do not edit `flake.nix` or `flake.lock` manually. `home-manager` and `nixpkgs-lib` already follow `nixpkgs`, so the rev is a complete pin for the heavy package set.

## 2. Aspects and settings

`modules/nix-cache/client.nix` defines typed options under the aspect's
`settings`, with defaults for every value:

```nix
den.aspects.nix-cache.settings = {
  url = lib.mkOption { default = "http://nix-cache.local:5000"; ... };
  publicKey = lib.mkOption { default = "nix-cache.local-1:REPLACE_ME="; ... };
  sshTarget = lib.mkOption { default = "builder@nix-cache.local"; ... };
  stateDir = lib.mkOption { default = "/var/lib/nix-auto-build"; ... };
  repoUrl = lib.mkOption { default = "https://example.invalid/you/nix-config-den.git"; ... };
  branch = lib.mkOption { default = "main"; ... };
  keyPath = lib.mkOption { default = "/var/lib/harmonia/cache-priv-key.pem"; ... };
};
```

Override them per host as needed. Expose two aspects:

```nix
den.aspects.nix-cache          # client config
den.aspects.nix-cache.server   # server config; includes nix-cache
```

Usage:

```nix
# on each client host
den.aspects.igloo.includes = [ den.aspects.nix-cache ];

# on the cache host
den.aspects.<cache-host>.includes = [ den.aspects.nix-cache.server ];
```

If every host should get the client aspect without editing each host, add this inside `modules/nix-cache/client.nix`:

```nix
den.default.includes = [ den.aspects.nix-cache ];
```

The server host still needs its own real hardware config, SSH user, and authorized keys. Those stay outside this aspect.

## 3. Client aspect

```nix
den.aspects.nix-cache.nixos = { host, lib, ... }: {
  nix.settings = {
    substituters = lib.mkAfter [ host.settings.nix-cache.url ];
    trusted-public-keys = lib.mkAfter [ host.settings.nix-cache.publicKey ];
  };
};
```

`lib.mkAfter` keeps `cache.nixos.org` as a fallback.

The same aspect adds the `nixcacheupdate` script to
`environment.systemPackages`, so it is available on every client host. See
section 6.

## 4. Server aspect

`den.aspects.nix-cache.server` includes `den.aspects.nix-cache`. Its `nixos`
module binds `cache = host.settings.nix-cache;` and adds:

```nix
services.harmonia.cache = {
  enable = true;
  signKeyPaths = [ cache.keyPath ];
  settings = {
    bind = "[::]:5000";
    priority = 50;
    workers = 4;
  };
};

services.harmonia.gc = {
  enable = true;
  automatic = true;
  dates = "weekly";
  keepRecent = "7d";
  deleteOlderThan = "30d";
  ensureFree = "20%";
  gcRootsDirs = [ cache.stateDir ];
};

systemd.tmpfiles.rules = [
  "d /var/lib/harmonia 0700 root root -"
];

networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 5000 ];
# optional LAN interface:
# networking.firewall.interfaces."<lan-if>".allowedTCPPorts = [ 22 5000 ];

services.openssh.enable = true;
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

Do not use global `allowedTCPPorts` for 5000 or 22. Rely on Tailscale/LAN interface rules. Harmonia has no authentication; the network restriction is the security boundary.

Do not enable `nix.gc.automatic`; Harmonia's GC is cache-aware.

## 5. Auto-build service

Systemd service plus timer:

```nix
systemd.services.nix-auto-build = {
  description = "Build all NixOS hosts into Harmonia";
  path = [ pkgs.nix pkgs.git pkgs.jq pkgs.openssh pkgs.coreutils ];
  serviceConfig = {
    Type = "oneshot";
    User = "root";
    StateDirectory = "nix-auto-build";
    StateDirectoryMode = "0755";
    TimeoutStartSec = "3d";
    Nice = 10;
  };
  script = '' ... '';
};

systemd.timers.nix-auto-build = {
  wantedBy = [ "timers.target" ];
  timerConfig = {
    OnCalendar = "*-*-* 02:00:00";
    RandomizedDelaySec = "1h";
    Persistent = true;
  };
};
```

Script logic:

```bash
set -euo pipefail
export NIX_REMOTE=daemon

state=${cache.stateDir}
repo=$state/repo

if [ ! -d "$repo/.git" ]; then
  git clone --branch ${cache.branch} ${cache.repoUrl} "$repo"
fi

git -C "$repo" fetch origin ${cache.branch}
git -C "$repo" reset --hard origin/${cache.branch}
cd "$repo"

# only nixpkgs is updated
nix flake update nixpkgs

rev=$(jq -r '.nodes.nixpkgs.locked.rev' flake.lock)
test -n "$rev"
test "$rev" != "null"

# discover all NixOS hosts in this repo
hosts=$(nix eval --json .#nixosConfigurations --apply builtins.attrNames | jq -r '.[]')

for host in $hosts; do
  echo "building $host"
  if nix build ".#nixosConfigurations.$host.config.system.build.toplevel" \
       --out-link "$state/result-$host" \
       --print-out-paths \
       BUILD_ARGS; then
    printf '%s\n' "$rev" > "$state/$host.rev.tmp"
    mv "$state/$host.rev.tmp" "$state/$host.rev"
  else
    echo "build failed for $host; keeping previous rev"
  fi
done
```

This builds every host present in the cloned repo, including hosts added after the cache server was deployed. A failed host retains its previous rev file.

Notes:

- `nix eval .#nixosConfigurations` includes all NixOS hosts across systems. If aarch64 hosts are added later, configure binfmt/remote builders or those builds will fail and keep their old rev.
- Darwin hosts are not in `nixosConfigurations`; they need a Darwin builder.
- If any host fails to evaluate, discovery fails before any builds; fix the eval error.
- The cache host itself is built if it is a `nixosConfigurations` entry.

## 6. Update script

The client aspect installs `nixcacheupdate` via
`environment.systemPackages`; the flake no longer exposes a per-system
package for it.

```bash
nixcacheupdate switch
nixcacheupdate build
nixcacheupdate --host igloo test
```

Script behavior:

- Action defaults to `switch`; pass `build`, `boot`, `test`, `dry-activate`, etc.
- Host defaults to `NIX_CACHE_HOST` or `hostname -s`; allow `--host`.
- SSH target defaults to `cache.sshTarget`; allow `NIX_CACHE_SSH` override.
- Read `/var/lib/nix-auto-build/<host>.rev` with `BatchMode=yes` and a timeout.
- Validate the rev is non-empty.
- Run:

```bash
sudo nixos-rebuild "$action" \
  --flake ".#$host" \
  --override-input nixpkgs "github:NixOS/nixpkgs/$rev" \
  "$@"
```

Fail clearly if the cache host is unreachable. An optional `--no-cache` can fall back to a normal rebuild.

## 7. Key bootstrap

Once on the cache host:

```bash
sudo install -d -m 0700 /var/lib/harmonia
sudo nix-store --generate-binary-cache-key \
  nix-cache.local-1 \
  /var/lib/harmonia/cache-priv-key.pem \
  /var/lib/harmonia/cache-pub-key.pem
sudo chmod 600 /var/lib/harmonia/cache-priv-key.pem
```

Put the public key contents into `den.aspects.nix-cache.settings.publicKey` (or override it per host), then redeploy the server. Back up the private key; losing it requires rotating the trusted key on all clients.

## 8. Rollout and verification

1. Confirm `modules/dendritic.nix` pins `nixpkgs` to GitHub; run `nix run .#write-flake` if it changed.
2. Add `modules/nix-cache/client.nix` and `modules/nix-cache/server.nix`.
3. Include `den.aspects.nix-cache` on client hosts and `den.aspects.nix-cache.server` on the cache host.
4. Add real hardware config and SSH keys for the cache host.
5. `nix flake check`.
6. Deploy the cache host.
7. Generate the signing key and set the public key; redeploy/restart Harmonia.
8. Trigger the build:

```bash
systemctl start nix-auto-build
journalctl -u nix-auto-build -f
ls /var/lib/nix-auto-build
cat /var/lib/nix-auto-build/igloo.rev
```

9. Verify Harmonia:

```bash
curl -fsS http://nix-cache.local:5000/nix-cache-info
nix store ping --store http://nix-cache.local:5000
```

10. Deploy a client and test:

```bash
nixcacheupdate build
```

11. Confirm the client uses the exact server rev and gets cache hits rather than compiling.

## Limits

- Only `nixpkgs` is updated nightly. `den`, `flake-file`, `home-manager`, and `import-tree` stay at the cloned `main` lock. If a client has newer copies of those inputs, heavy nixpkgs packages are still cached, but small activation/eval differences may rebuild locally.
- Harmonia serves the whole local store, so keep it on LAN/Tailscale only.
- The cache host's hostname should match the flake host key, or always pass `--host` to `nixcacheupdate`.
- Stale `<host>.rev` files for removed hosts are harmless; optionally clean them in the build script.
