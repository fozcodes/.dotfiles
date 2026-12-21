# Home Manager

This configuration starts the migration from rcm on Work Mac. It currently declares three Ghostty themes. The existing Home Manager configuration remains separate.

Run the apply command from this repository:

```sh
./apply-home.sh work-mac
```

The command stops if an existing theme target is not a Home Manager link. On Work Mac, Home Manager owns these three themes and rcm excludes them. On another installation, inspect any existing links and prepare a recovery plan before transferring ownership.

Use `./apply-home.sh work-mac` instead of `home-manager switch`. The plain command selects the bootstrap configuration, which does not declare these themes.

The command uses a `path:` flake reference to include only this directory. The configuration reads the three theme files separately from the repository. It uses `--impure` to read the repository path, user name, and home directory from the environment. Keep private files out of this directory and the declared theme files. Do not use a Git flake reference for the repository without checking its full source boundary.

The command does not install Homebrew or App Store software. It does not remove packages. The lock file starts with the inputs from the bootstrap configuration. Update it only as a separate, reviewed change.

## Private files

`private-files.nix` provides links to files outside the Nix store. A required file stops the configuration when it is missing. A file can also be marked optional. The source path must be relative to an absolute private directory. The store contains the link path, not the private file contents. File names and paths are not secret.

The Work Mac configuration does not use this module yet. `paramount.fish` remains under rcm until its handoff is approved.

## Fish discovery

`discover-fish.py` lists files under `config/fish/conf.d` without reading their contents. It marks Git-tracked files as shared and all other files as local. `discovered-fish.nix` uses store snapshots for shared files and external links for local files. Discovery currently rejects symlinks and special files.

The apply command does not use discovery yet. Discovery can compare its results with a previous Home Manager generation. It stops when a previously managed Fish file is missing, unless `--allow-removals` is passed with that generation. The apply command must supply the current generation before enabling discovery.
