{
  languages.lean4.enable = true;
  harness.fork = "lean4lean";

  scripts.lean4lean-build = {
    description = "Build Lake targets in the source fork";
    exec = ''
      set -eu
      src=$(fork-src)
      cd "$src"
      exec lake build "$@"
    '';
  };

  harness.dev.lean4lean = {
    description = "Replay Lean modules with the checkout's kernel";
    exec = ''
      set -eu
      src=$(fork-src)
      cd "$src"
      exec lake exe lean4lean "$@"
    '';
  };

  tasks."lean4lean:check" = {
    description = "Build the fork, regression tests and experiments, then exercise both replay modes";
    before = [ "devenv:enterTest" ];
    exec = ''
      set -eu
      lean4lean-build
      lean4lean-build Lean4Lean.Tests Lean4Lean.Experimental
      lean4lean-dev Init.Core
      lean4lean-dev --fresh Init.System.IO
    '';
  };
}
