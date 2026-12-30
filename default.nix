# Plain Nix consumer. Workspace evaluation is never required to build a package.
{
  inputsOverrides ? { },
  sourceInfo ? { },
}:
let
  lock = builtins.fromJSON (builtins.readFile ./devenv.lock);
  spec = builtins.fromJSON (builtins.readFile ./production/devenv.yaml);
  root = lock.nodes.${lock.root}.inputs;
  names = [
    "nixpkgs"
    "flake-parts"
  ]
  ++ builtins.attrNames spec.inputs;

  # Follow paths are relative to the lock root, including nested follows.
  resolve =
    ref:
    if builtins.isList ref then
      builtins.foldl' (key: alias: resolve lock.nodes.${key}.inputs.${alias}) lock.root ref
    else
      ref;
  id = name: resolve (root.${name} or (throw "Missing production input ${name}. Run pins."));
  overrides = map (
    name:
    if builtins.elem name names then
      {
        name = id name;
        value = inputsOverrides.${name};
      }
    else
      throw "Unknown production override: ${name}"
  ) (builtins.attrNames inputsOverrides);
  replaced = builtins.listToAttrs overrides;
  get = ref: nodes.${resolve ref};
  nodes = builtins.mapAttrs (key: node: replaced.${key} or (evaluate node)) lock.nodes;

  evaluate =
    node:
    let
      inherit (node) locked;
      # Live siblings may contain private files and local build artifacts.
      live = locked.type == "path" && !(locked ? narHash);
      source =
        if live then
          {
            outPath =
              if builtins.substring 0 1 locked.path == "/" then /. + locked.path else ./. + "/${locked.path}";
          }
        else
          builtins.fetchTree (removeAttrs locked [ "dir" ]);
      outPath = source.outPath + (if locked ? dir then "/${locked.dir}" else "");
      deps = builtins.mapAttrs (_: get) (node.inputs or { });
      result = (import (outPath + "/flake.nix")).outputs (deps // { self = flake; });
      flake =
        result
        // source
        // {
          inherit outPath;
          inputs = deps;
          outputs = result;
          sourceInfo = source;
          _type = "flake";
          _flake = true;
        };
    in
    if node.flake or true then flake else source // { inherit outPath; };

  # A plain project's lock belongs to that project. Only its explicit
  # follows cross the boundary, carrying already resolved parent inputs.
  projectInput =
    name: source:
    let
      dep = outputs.projectInputs.${name} or { };
      binding =
        child: edge:
        inputs.${edge.follows} or (throw "Unknown follow target for ${name}.${child}: ${edge.follows}");
      project = import source {
        sourceInfo = source;
        inputsOverrides = builtins.mapAttrs binding (dep.inputs or { });
      };
    in
    if !(dep.project or false) || source ? projectInputs then
      source
    else
      project
      // {
        # flake-parts exposes per-system dependencies through inputs'.
        _type = "flake";
        _flake = true;
      };
  inputs = builtins.listToAttrs (
    map (name: {
      inherit name;
      value = if spec.inputs ? ${name} then projectInput name nodes.${id name} else nodes.${id name};
    }) names
  );
  inherit (inputs.nixpkgs) lib;
  outputs =
    inputs.flake-parts.lib.mkFlake
      {
        inputs = inputs // {
          inherit self;
        };
      }
      {
        imports = lib.filter (p: lib.hasSuffix ".nix" (toString p)) (
          lib.filesystem.listFilesRecursive ./modules
        );
      };
  self =
    sourceInfo
    // outputs
    // {
      inherit inputs outputs sourceInfo;
      outPath = toString ./.;
    };
in
if lock.version != 7 then
  throw "Unsupported devenv.lock version. Update project-template."
else if builtins.length overrides != builtins.length (builtins.attrNames replaced) then
  throw "Conflicting overrides target the same locked dependency"
else
  self
