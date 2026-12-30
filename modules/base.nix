# Declare project.inputs.<name> next to its consumer in modules/. Run pins.
{ config, lib, ... }:
{
  options.project.inputs = lib.mkOption {
    type = lib.types.attrsOf lib.types.attrs;
    default = { };
    description = "Inputs for production and development, in devenv input syntax.";
  };
  config = {
    systems = [ "x86_64-linux" ];
    flake.projectInputs = config.project.inputs;
  };
}
