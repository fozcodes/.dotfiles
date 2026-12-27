# How it works

[Home Manager](https://github.com/nix-community/home-manager) applies this
repository to the computer that holds the clone. The repository does not name the
computers that use it.

## The parts

- `flake.nix` is the start. It reads `machine.toml` and chooses files in `computers/`.
- `computers/` lists what each kind of computer gets. Every computer gets
  `common.nix`. A computer with a desktop also gets `workstation.nix`, and a Mac also
  gets `mac.nix`. `settings.nix` defines what `machine.toml` can contain.
- `programs/` has one folder for each program with configuration. Its `default.nix`
  installs the program and links its files.
- `packages/` lists the tools that need no configuration here.
- `system/` has fonts and system behavior.
- `lib/` has the Nix code that makes links and merges settings.

`machine.toml` describes this computer. Git ignores it. Copy it from
`machine.example.toml`. Nix detects the operating system, user name, and home
directory.

## Add a program

This is `programs/tmux/default.nix`:

```nix
{ pkgs, ... }:
{
  home.packages = [ pkgs.tmux ];
  dotfiles.links.tmux.".tmux.conf" = "tmux.conf";
}
```

It installs tmux and links `~/.tmux.conf` to `programs/tmux/tmux.conf`. If an app
keeps its whole folder here, put the files in a `config/` folder and link that.

- `dotfiles.links` is for tracked files. A missing file stops the build.
- `dotfiles.privateLinks` is for files that Git ignores. A missing file gives a
  warning and no link.

To stop using a program, delete its folder and its line in `computers/`.

## Apply a change

`apply.sh` builds the configuration, then checks each home path. If a path is not a
Home Manager link, the script stops and changes nothing. Inspect the file and move it.

Use the script instead of a plain `home-manager switch`. The plain command can select a
different configuration.

To go back to an earlier generation, find its path and run its `activate` script:

```sh
home-manager generations
/nix/store/<path>/activate
```

This restores links and packages. It does not restore the contents of linked files. Use
Git for those.

## Libraries for ASDF

ASDF compiles Python and Erlang on this computer. `programs/asdf/libraries.nix`
supplies the libraries. A compiled runtime needs the exact library set that it was
compiled with, so Nix keeps each set in `~/.local/state/dotfiles/asdf-libraries`.
Delete an old link there only after you compile all runtimes again.

## Settings that an app also writes

Some apps write to their own settings file. For these files, `dotfiles.mergedSettings`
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

## Nix inputs

The apply script uses a `git+file:` reference, so Nix copies only tracked files to its
store. Every user of the computer can read the store. Ignored files, such as
`machine.toml` and private files, do not enter it.

`flake.lock` pins the versions of all tools. To update them, run `nix flake update`,
apply, and commit the file. `nixpkgs-unstable` supplies the few packages that are too old
in the main release.

## Custom packages

Each file in `packages/custom/` has a fixed version and a checksum. These packages do not
update with `flake.lock`. Change the version and the checksum by hand.

## Tests

- `tests/configurations-test.sh` evaluates each supported use case: Mac workstation,
  Linux workstation, and Linux server.
- `tests/apply-test.sh` tests the apply script.
- `tests/merge-json-test.sh` tests the merge of settings files.
- `tests/bootstrap-test.sh` tests the setup script.

The tests do not apply a configuration.
