# Home Manager

Home Manager applies the configuration in `nix/home.nix` to a named computer.
`nix/flake.nix` selects the configuration and its Nix inputs. The repository is
the source for the managed files.

To apply a configuration, run the apply script from the repository root:

```sh
./apply-home.sh work-mac
```

The script selects the named configuration and checks for conflicting files.
If a destination is not a Home Manager link, the script stops. Inspect the file
and prepare a recovery plan before transferring ownership.

Use the apply script instead of a plain `home-manager switch`. The plain command
may select a different Home Manager configuration.

## Live links

Home Manager links managed files and directories to their sources outside the
Nix store. Changes and deletions take effect immediately. New files in a managed
directory are available immediately, whether Git tracks them or not. Home
Manager cannot roll back the contents.

The Nix store contains the directory paths, not their contents. File names and
paths are not secret. Keep private files outside the `nix/` directory.

## Nix inputs

The apply script uses a `path:` flake reference for the `nix/` directory. It
reads the repository path, user name, and home directory from the environment.
Do not use a Git flake reference for the repository without checking which files
Nix will copy into the store.

`flake.lock` pins the Nix inputs. Update it as a separate, reviewed change.
