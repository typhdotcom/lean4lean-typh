# lean4lean-typh

Companion repo for the `github:typhdotcom/lean4lean` fork (see
`~/docs/FORKS.md`). The fork checkout lives as a sibling at
`../forks/lean4lean` (single `main` branch, source changes and `README.md`
only).

- Build and test local fork edits from here with `nu tasks.nu build` (or run
  `lake` inside `../forks/lean4lean` from this devshell).
- Lake consumers pin `https://github.com/typhdotcom/lean4lean` directly in
  `lakefile.toml`; bump `lean4lean-src` here with
  `nix flake update lean4lean-src` when tracking a newer fork commit.
