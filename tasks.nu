const root = path self .

# Resolve the sibling fork checkout: LEAN4LEAN_SRC, ../forks/lean4lean, or ../lean4lean.
def fork-src []: nothing -> path {
    if ($env.LEAN4LEAN_SRC? | is-not-empty) {
        return ($env.LEAN4LEAN_SRC | path expand)
    }
    let candidates = [
        ($root | path join .. forks lean4lean | path expand)
        ($root | path join .. lean4lean | path expand)
    ]
    let found = ($candidates | where {|c| $c | path exists })
    if ($found | is-empty) {
        error make {msg: $"fork checkout not found (checked ($candidates | str join ', '); set LEAN4LEAN_SRC)"}
    }
    $found.0
}

def main [] {
    print "usage: nu tasks.nu <task>"
    print ""
    print "tasks:"
    print "  check            evaluate the flake and run its checks"
    print "  fmt              rewrite the tree with the flake's formatters"
    print "  build [ARGS...]  run lake build in the sibling fork checkout"
}

# Evaluate the flake and run its checks
def "main check" [] {
    nix flake check
}

# Rewrite the tree with the flake's formatters
def "main fmt" [] {
    nix fmt
}

# Run lake build in the sibling fork checkout
def --wrapped "main build" [...args: string] {
    cd (fork-src)
    lake build ...$args
}
