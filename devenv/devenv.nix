# Entry point, owned by the template. Auto-imports every sibling *.nix module
# under devenv/; add dev-only inputs in devenv/devenv.yaml.
{ lib, ... }:
{
  imports = lib.filter (p: lib.hasSuffix ".nix" (toString p) && p != ./devenv.nix) (
    lib.filesystem.listFilesRecursive ./.
  );
}
