# General Instructions

- Prefer tool calls over shell commands!

## Sandbox

You are in a sandbox. Do not try to work around it.

- `coreutils` are availble
- If you need other tools, ask the user to provide it.

## Temp dir

Use `/tmp/opencode` for anything ephemeral: exploring third-party repos,
throwaway test programs, experiments, generated notes, build output.

- One dir per task: `/tmp/opencode/<topic>/`. Never dump loose files.
- Assume it is wiped on reboot — nothing durable lives there.
- Never put secrets, keys, or anything git-tracked there.
- Do not create scratch files inside a repo working tree (`*.orig`, `test.py`,
  `scratch/`, ...). If you need a file next to repo code, write it to
  `/tmp/opencode/<topic>/` and reference it by absolute path.
- Clone external repos read-only under `/tmp/opencode/repos/<name>` instead of
  vendoring or checking them out in the project.
- Clean up after yourself: `rm -rf /tmp/opencode/<topic>` when done.
- In a Nix flake, `/tmp` paths are impure/not visible to the build sandbox.
  Use scratch space for investigation only, never as a flake input or path
  reference.

