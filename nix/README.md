# Home Manager

Home Manager applies the configuration in `nix/home/` to the computer that holds
this clone. The repository is the source for the managed files. It does not name
the computers that use it.

## Apply the configuration

Describe the computer once. Git ignores `machine.toml`:

```sh
cp machine.example.toml machine.toml
```

Edit the use and features in the file. `nix/machine.nix` defines the permitted
values. Nix detects the operating system, user name, and home directory.

Then run the apply script from the repository root:

```sh
./apply-home.sh --check   # build and find conflicts only
./apply-home.sh           # build and apply
```

The script reads the managed paths from the build and checks for conflicts.
If a destination is not a Home Manager link, the script stops. Inspect the file
and prepare a recovery plan before transferring ownership.

Use the apply script instead of a plain `home-manager switch`. The plain command
may select a different Home Manager configuration.

To go back to an earlier generation, find its path and run its `activate` script:

```sh
home-manager generations
/nix/store/<path>/activate
```

This restores links and packages. It does not restore the contents of live files.

## Organization

- `nix/home/` has one module for each topic. Every computer gets these modules.
- `nix/home/workstation/` has configuration for a computer with a desktop.
- `nix/home/darwin/` has configuration for macOS only.
- A module for an optional feature does nothing until `machine.toml` lists it.

To manage a file, add its repository path to one module. The home path is the
same path with a leading dot, except for paths in `Library/`:

- `dotfiles.live` is for tracked files. A missing file stops the build.
- `dotfiles.private` is for files that Git ignores. A missing file gives a
  warning and no link.

## Libraries for ASDF

ASDF compiles Python and Erlang on this computer. `nix/packages/asdf-libraries.nix`
supplies the libraries. A compiled runtime needs the exact library set that it was
compiled with, so Nix keeps each set in `~/.local/state/dotfiles/asdf-libraries`.
Delete an old link there only after you compile all runtimes again.

## Settings that an app also writes

Some apps write to their own settings file. For these files, `dotfiles.mergedJson`
keeps a real file in the home directory. Each apply sets the keys from two files
in the repository and keeps all other keys:

- `<name>.shared.json` applies to every computer.
- `<name>.overrides.json` is optional and applies to this computer only. Git
  ignores it. A value replaces the shared value. List entries are added to the
  shared list.

A change that the app makes to one of these keys lasts until the next apply. To
keep the change, edit the file in the repository. Do not put secrets in these
files.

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

## Tests

- `nix/tests/configurations-test.sh` evaluates each supported use case: Mac
  workstation, Linux workstation, and Linux server.
- `nix/tests/apply-home-test.sh` tests the apply script.
- `nix/tests/merge-json-test.sh` tests the merge of settings files.

The tests do not apply a configuration.
