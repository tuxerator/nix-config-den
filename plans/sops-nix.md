# sops-nix secrets

## Locked decisions

- Use **age** keys (not GPG).
- Three secret files:
  - `secrets/secrets.yaml` — shared (admin + igloo + tux)
  - `secrets/hosts/igloo.yaml` — igloo only (admin + igloo)
  - `secrets/users/tux.yaml` — tux only (admin + tux)
- Import both the NixOS and Home Manager sops-nix modules.
- Wire the aspect explicitly into `igloo` and `tux`, matching the `nix-cache` pattern.
- New hosts/users get their own file + `.sops.yaml` rule; they are **not** added to the shared file unless needed.
- All Nix secret paths are anchored at the repository root with `inputs.self + "/secrets/..."`, so moving `modules/*.nix` never breaks them.
- No `hosts.nix` changes.

## Files

```text
modules/dendritic.nix    # edit: add sops-nix input
modules/sops.nix         # new: den.aspects.sops + shared secrets
modules/igloo.nix        # edit: include aspect + host-only secrets
modules/tux.nix          # edit: include aspect + user-only secrets
.sops.yaml               # new: recipients / creation rules
secrets/secrets.yaml     # new: shared encrypted secrets
secrets/hosts/igloo.yaml # new: igloo-only encrypted secrets
secrets/users/tux.yaml   # new: tux-only encrypted secrets
```

All files under `modules/` are auto-imported by `import-tree`. Do not edit
`flake.nix` or `flake.lock` by hand.

## 1. `modules/dendritic.nix`

Add the input to `flake-file.inputs`:

```nix
flake-file.inputs = {
  # existing inputs...
  sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

Regenerate the flake:

```bash
nix run .#write-flake
```

## 2. `modules/sops.nix`

```nix
{ inputs, den, ... }:
{
  den.aspects.sops = {
    nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];
      sops = {
        defaultSopsFile = inputs.self + "/secrets/secrets.yaml";
        age.keyFile = "/var/lib/sops-nix/key.txt";
        age.generateKey = true;
      };
    };

    homeManager =
      { config, ... }:
      {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];
        sops = {
          defaultSopsFile = inputs.self + "/secrets/secrets.yaml";
          age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
        };
      };
  };
}
```

Shared secrets live here, e.g.:

```nix
sops.secrets.example = { };        # in the nixos block
sops.secrets.example-user = { };   # in the homeManager block
```

## 3. `modules/igloo.nix`

```nix
{ inputs, den, ... }:
{
  den.aspects.igloo.includes = [
    den.aspects.nix-cache
    den.aspects.sops
  ];

  den.aspects.igloo.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.hello ];

      sops.secrets.wifi-password = {
        sopsFile = inputs.self + "/secrets/hosts/igloo.yaml";
      };
    };
}
```

Keep the existing `provides.to-users.homeManager` block unchanged.

## 4. `modules/tux.nix`

```nix
{ inputs, den, ... }:
{
  den.aspects.tux.includes = [
    den.batteries.define-user
    den.batteries.primary-user
    (den.batteries.user-shell "fish")
    den.aspects.sops
  ];

  den.aspects.tux.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.htop ];

      sops.secrets.ssh-key = {
        sopsFile = inputs.self + "/secrets/users/tux.yaml";
      };
    };
}
```

`sopsFile` overrides `defaultSopsFile` per secret. Host-only and user-only
secrets never land in the shared file.

## 5. Bootstrap keys and `.sops.yaml`

Create the admin age key (user):

```bash
mkdir -p ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
age-keygen -y ~/.config/sops/age/keys.txt   # admin public key
```

Start `.sops.yaml` with the admin key and the final rule shape. Specific rules
must come first (sops uses the first match):

```yaml
keys:
  - &admin age1...   # your key

creation_rules:
  - path_regex: secrets/hosts/igloo\.(yaml|json|env|ini)$
    key_groups:
      - age:
          - *admin

  - path_regex: secrets/users/tux\.(yaml|json|env|ini)$
    key_groups:
      - age:
          - *admin

  - path_regex: secrets/[^/]+\.(yaml|json|env|ini)$
    key_groups:
      - age:
          - *admin
```

Create the three encrypted files (admin-only for now):

```bash
mkdir -p secrets/hosts secrets/users
nix shell nixpkgs#sops --command sops secrets/secrets.yaml
nix shell nixpkgs#sops --command sops secrets/hosts/igloo.yaml
nix shell nixpkgs#sops --command sops secrets/users/tux.yaml
```

Add placeholder keys and save.

Deploy igloo once **before defining any `sops.secrets`** so the host key is
generated:

```bash
nix run .#igloo -- switch
```

Collect the host and user public keys:

```bash
sudo age-keygen -y /var/lib/sops-nix/key.txt   # igloo

# as tux on igloo:
mkdir -p ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
age-keygen -y ~/.config/sops/age/keys.txt      # tux
```

Add them to `.sops.yaml` and finish the rules:

```yaml
keys:
  - &admin age1...
  - &igloo age1...
  - &tux age1...

creation_rules:
  - path_regex: secrets/hosts/igloo\.(yaml|json|env|ini)$
    key_groups:
      - age:
          - *admin
          - *igloo

  - path_regex: secrets/users/tux\.(yaml|json|env|ini)$
    key_groups:
      - age:
          - *admin
          - *tux

  - path_regex: secrets/[^/]+\.(yaml|json|env|ini)$
    key_groups:
      - age:
          - *admin
          - *igloo
          - *tux
```

Re-encrypt each file's data key for the new recipients:

```bash
nix shell nixpkgs#sops --command sops updatekeys secrets/secrets.yaml
nix shell nixpkgs#sops --command sops updatekeys secrets/hosts/igloo.yaml
nix shell nixpkgs#sops --command sops updatekeys secrets/users/tux.yaml
```

## 6. Add the actual secrets

Edit each file and add the keys referenced in Nix:

```bash
nix shell nixpkgs#sops --command sops secrets/secrets.yaml
nix shell nixpkgs#sops --command sops secrets/hosts/igloo.yaml
nix shell nixpkgs#sops --command sops secrets/users/tux.yaml
```

Examples:

```yaml
# secrets/hosts/igloo.yaml
wifi-password: ...
```

```yaml
# secrets/users/tux.yaml
ssh-key: |
  -----BEGIN OPENSSH PRIVATE KEY-----
  ...
```

The YAML key defaults to the secret name; use `key = "..."` to decouple.

## 7. Rollout and verification

1. Add the input and run `nix run .#write-flake`.
2. Add `modules/sops.nix` and wire the aspect into `igloo` and `tux`.
3. Bootstrap `.sops.yaml` and the three encrypted files.
4. Deploy igloo once to generate `/var/lib/sops-nix/key.txt`.
5. Add the igloo and tux age recipients, run `sops updatekeys`.
6. Add `sops.secrets` definitions and the real secret values.
7. `git add` the encrypted secret files (Nix flakes evaluate from the git
   tree; untracked files are invisible to `inputs.self`).
8. `nix flake check`.
9. `nix run .#igloo -- switch`.
10. Verify:

```bash
sudo cat /run/secrets/wifi-password
cat ~/.config/sops-nix/secrets/ssh-key   # as tux
```

## Adding a new host later

1. Add `&newhost` to `.sops.yaml`.
2. Add a `secrets/hosts/newhost.yaml` rule before the shared rule.
3. Create `secrets/hosts/newhost.yaml`.
4. Add `sopsFile = inputs.self + "/secrets/hosts/newhost.yaml";` secrets in that
   host's aspect.
5. Run `sops updatekeys` on that file only.
6. Do **not** add the host to `secrets/secrets.yaml` unless it needs shared
   secrets.

## Notes and limits

- Commit `.sops.yaml` and all encrypted `secrets/**` files; never commit
  `keys.txt` or any private age key.
- Secrets decrypt at activation, never at evaluation.
- `.sops.yaml` rule order matters: host/user rules before the shared rule.
- `.sops.yaml` `path_regex` values are matched against the path passed to sops.
  Run `sops` from the repository root, or pass `--config .sops.yaml`.
- The Home Manager module needs the user age key to exist and be unencrypted
  (no passphrase) before HM secrets are defined.
- If you prefer SSH host keys instead of a generated age key, enable
  `services.openssh` and drop `sops.age.generateKey`; the rest is unchanged.
- `nix flake check` only hashes the encrypted files, so CI does not need the
  private keys.
