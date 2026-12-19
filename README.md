# lean4lean-typh

Development shell and task wrapper for the
[typhdotcom/lean4lean](https://github.com/typhdotcom/lean4lean) fork.

## Tasks

Run against the sibling fork checkout (`../forks/lean4lean`, `../lean4lean`, or
`$env.LEAN4LEAN_SRC`):

```nu
nu tasks.nu build  # run lake build in the fork checkout
nu tasks.nu check  # nix flake check
nu tasks.nu fmt    # nix fmt
```

[Apache License 2.0](LICENSE)
