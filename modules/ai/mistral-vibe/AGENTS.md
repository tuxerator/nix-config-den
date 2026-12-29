# General Instructions

- Prefer tool calls over shell commands!

## Sandbox

You are in a sandbox. Do not try to work around it.

- `coreutils` are availble
- `nix` is not availble, do not try to execute `nix` commands
- If you need other tools, ask the user to provide it.

## Scratch pad

Use your scratch pad for anything ephemeral: exploring third-party repos,
throwaway test programs, experiments, generated notes, build output.

- Assume it is wiped on reboot — nothing durable lives there.
- Never put secrets, keys, or anything git-tracked there.
- Do not create scratch files inside a repo working tree (`*.orig`, `test.py`,
  `scratch/`, ...). If you need a file next to repo code, write it to
  the scratch pad and reference it by absolute path.
- Clone external repos read-only to the scratch pad instead of
  vendoring or checking them out in the project.
- In a Nix flake, scratch pad paths are impure/not visible to the build sandbox.
  Use scratch space for investigation only, never as a flake input or path
  reference.
