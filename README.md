# tshmux

tmux configuration module for the cabanashmul ecosystem — terminal multiplexer setup, reproducible and portable.

-> Full docs: [cabanashmul.dev](https://cabanashmul.dev)

## Position in the dependency tree

tshmux is a mini-spine root that owns [vigil.tmux](https://github.com/shmul95/vigil.tmux)
(flake input `vigil`). The Home Manager module imports vigil's module
unconditionally, so the child's options always exist, and adds one switch:

- `programs.tshmux.vigil.enable` (default `false`): enables vigil.tmux and wires
  its `run-shell` line into `programs.tshmux.extraConfig`. It only takes effect
  while `programs.tshmux.enable` is true (the cascade lives in the vigil module).

`programs."vigil-tmux".*` stays the child's own namespace: setting
`programs."vigil-tmux".enable` directly (or `lib.mkForce false`) keeps working,
the bridge is a `mkDefault`.

Checks: `nix build .#checks.x86_64-linux.vigil-tree` and `bash tests/mutate-check.sh`
(mutation control proving the check can fail). The `home-manager` input is
checks-only and pinned to the date of the locked nixpkgs.
