# lean4lean-typh

Development environment for the [Lean4Lean fork](https://github.com/typhdotcom/lean4lean).
Run commands in this companion. The source lives at `../lean4lean` in
Construct or `../forks/lean4lean` in a standalone checkout. Set
`LEAN4LEAN_SRC` to select another source directory.

```nu
devenv shell -- fork-src
devenv shell -- lean4lean-build
devenv shell -- lean4lean-build Lean4Lean.Tests
devenv shell -- lean4lean-dev Init.Core
devenv shell -- lean4lean-dev --fresh Init.System.IO
```

Elan selects the fork's toolchain. Lake uses the fork's manifest and
restores cached artifacts into its build tree. Downstream projects pin
the source directly in Lake.

## Checks

```nu
devenv shell -- fmt
devenv test
devenv tasks run harness:check-landable
```

The test builds the default targets, tests and experiments, then replays
`Init.Core` and rechecks `Init.System.IO` with all its imports in an empty
environment. The fork documents the unfinished proofs that emit warnings.
