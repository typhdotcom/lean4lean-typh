# Use the production graph for project outputs in the workspace.
{ _module.args.production = import ../. { }; }
