{
  description = "Project templates";

  outputs =
    { self }:
    let
      entries = builtins.readDir ./.;
      # Every directory is a template, described by its own flake's description.
      names = builtins.filter (name: entries.${name} == "directory") (builtins.attrNames entries);
      template = name: {
        path = ./${name};
        description = (import ./${name}/flake.nix).description;
        welcomeText = "Run `direnv allow` to enter the dev shell.";
      };
    in
    {
      templates =
        builtins.listToAttrs (
          map (name: {
            inherit name;
            value = template name;
          }) names
        )
        // {
          rust = template "rust" // {
            description = "Rust workspace: fenix toolchain, xtask CI, cargo-deny, just";
            welcomeText = ''
              Rename the `app` package in `Cargo.toml` and `src/bin/app.rs`, then run `direnv allow` and `just ci`.
            '';
          };
        };
    };
}
