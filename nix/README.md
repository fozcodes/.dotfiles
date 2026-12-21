# Home Manager

This configuration starts the migration from rcm on Work Mac. It declares the Fish `conf.d` directory and the Ghostty configuration directory. The existing bootstrap configuration remains separate.

Run the apply command from this repository:

```sh
./apply-home.sh work-mac
```

The command stops if either destination is not a Home Manager directory link. On Work Mac, Home Manager owns both directories and rcm excludes them. On another installation, inspect the existing contents and prepare a recovery plan first.

Use `./apply-home.sh work-mac` instead of `home-manager switch`. The plain command selects the bootstrap configuration, which does not declare these themes.

The command uses a `path:` flake reference to include only this directory. It uses `--impure` to read the repository path, user name, and home directory from the environment. Keep private files out of this directory. Do not use a Git flake reference for the repository without checking its full source boundary.

The command does not install Homebrew or App Store software. It does not remove packages. The lock file starts with the inputs from the bootstrap configuration. Update it only as a separate, reviewed change.

## Live directory links

Home Manager links the two directories to their sources outside the Nix store. New, changed, and deleted files take effect immediately. This includes tracked, ignored, and untracked files. Home Manager cannot roll back their contents.

The store contains the directory paths, not their contents. File names and paths are not secret. Keep private files outside the `nix/` flake directory.
