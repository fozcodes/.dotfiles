# How things are organized and how nix manages things

This doc has more details than [README.md](../README.md). It explains how the
configuration is organized and how Nix manages the tools and the configuration.
Idea being when I forget I can read this and remember how it works.

---

This repository contains the configuration of your programs and the list of your
tools. Nix installs the tools.
[Home Manager](https://github.com/nix-community/home-manager), which is a
program that uses Nix, puts the configuration in your home directory.

Home Manager does not copy most files. It makes a link, which is a pointer from
one path to another. For example, `~/.tmux.conf` is a link to
`programs/tmux/tmux.conf` in this repository.

## The folders

Each folder has one purpose:

- `programs/` has one folder for each program that has configuration here.
- `packages/` has lists of the tools that have no configuration here.
- `system/` has the fonts and the configuration of the operating system.
- `computers/` has lists of what each kind of computer gets.
- `lib/` has the Nix code that makes the links and merges configuration.
- `tests/` has the tests.

Every computer gets the items in `computers/common.nix`. A computer with a
desktop also gets the items in `computers/workstation.nix`. A Mac also gets the
items in `computers/mac.nix`.

## The configuration of one computer

The file `machine.toml` is the config for the computer you're running this on.
`machine.example.toml` shows what the file can contain.

Nix finds the operating system, your user name, and your home directory. You do
not write them in `machine.toml`. `flake.nix` reads `machine.toml` and selects
the correct files in `computers/`.

## Apply a change

When you edit a linked file, the program can read the change immediately. You do
not run a command. When you add a file, a tool, or a program, you must apply the
change:

1. If you made a new file, run `git add` on it. **Nix reads only the files that
   Git tracks.**
2. In the top folder of the repository, run `./apply.sh --check`. This command
   builds the configuration and finds conflicts. It does not change your home
   directory.
3. If the command shows a conflict, read the file at that path. Then move the
   file to a different location.
4. Run `./apply.sh`. This command builds the configuration and applies it.

A conflict is a file that Home Manager did not make, at a path that it needs. If
`apply.sh` finds a conflict, it stops before it changes your home directory.

Do not run `home-manager switch`. That command does not look for all conflicts,
and it can apply a different configuration.

## Add a program

Each folder in `programs/` has a file with the name `default.nix`. This is
`programs/tmux/default.nix`:

```nix
{ pkgs, ... }:
{
  home.packages = [ pkgs.tmux ];
  dotfiles.links.tmux.".tmux.conf" = "tmux.conf";
}
```

The `home.packages` line installs tmux. The `dotfiles.links` line makes the link
from `~/.tmux.conf` to `programs/tmux/tmux.conf`.

To add a program:

1. Make a folder for the program in `programs/`.
2. Put the configuration files of the program in the folder.
3. Write a `default.nix` file in the folder. Use the example above.
4. Add the folder to one list in `computers/`.
5. Apply the change.

If a program needs a link to a full folder, put its files in a folder with the
name `config`. Then make the link to `config`. `programs/ghostty/` is an
example.

To remove a program, delete its folder and its line in `computers/`. Then apply
the change.

## Private files

Some files must not be public, for example `programs/git/gitconfig.private`. Git
ignores these files. You copy them to each computer.

Use `dotfiles.privateLinks` for a private file. If the file is missing, Nix
shows a warning and does not make the link. Use `dotfiles.links` for all other
files. If one of those files is missing, the build stops.

## Files that a program also changes

Claude and Pi write to their own configuration files. A link does not work well
for these files. Each change by the program is then also a change in Git. Home
Manager keeps a normal file in the home directory instead. The
`dotfiles.mergedSettings` line in `default.nix` selects the file.

Two files in the program folder control the contents:

| File                      | Purpose                                         | In Git |
| ------------------------- | ----------------------------------------------- | ------ |
| `settings.shared.json`    | Values for every computer                       | Yes    |
| `settings.overrides.json` | Values for one computer. This file is optional. | No     |

When you apply a change, `apply.sh` writes the values from these two files to
the file in the home directory. It does not change other values. If the two
files have different values for one key, the value in `settings.overrides.json`
applies. If the key is a list, the result contains the items from both files.

If the program changes a value that is in one of these files, the next apply
replaces the change. To keep the change, edit the file in the repository. Do not
put passwords or tokens in these files.

## Go back to an earlier version

Home Manager records a generation each time that you apply a change. A
generation is a full version of your links and tools.

1. Run `home-manager generations`. The command shows the path of each
   generation.
2. Run the `activate` program in the generation that you want:

   ```sh
   /nix/store/<path>/activate
   ```

This procedure restores the links and the tools. It does not restore the
contents of linked files. Use Git to restore those. If a file moved after you
made the generation, its old link does not work.

## Update the tools

The file `flake.lock` records the exact version of each source of tools. The
versions do not change until you update this file.

1. In the top folder of the repository, run `nix flake update`.
2. Run `./apply.sh`.
3. Make sure that your tools work.
4. Commit `flake.lock`.

Most tools come from a release of Nix packages. A few tools are too old in the
release. They come from a second source with the name `nixpkgs-unstable`, which
gets new versions earlier.

The tools in `packages/custom/` do not come from these sources, because Nix does
not have a correct package for them. Most of these files contain a version and a
checksum, which is a code that identifies the exact download. To update such a
tool, change both values.

## The Nix store

The Nix store is the folder `/nix/store`. Nix keeps all tools there. Every user
of the computer can read it.

Nix also copies the files that Git tracks to the store. It does not copy ignored
files. Thus the contents of `machine.toml` and your private files do not go into
the store. The paths of private files do go into the store, so do not put a
secret in a file name.

## Libraries for ASDF

ASDF compiles Python and Erlang on your computer. Nix supplies the libraries for
this work. `programs/asdf/libraries.nix` has the list.

Python and Erlang always use the exact libraries that you compiled them with.
Nix does not know this and can delete a library that they need. To prevent this,
`apply.sh` keeps a link to each set of libraries in
`~/.local/state/dotfiles/asdf-libraries`.

Do not delete a link in that folder while a version of Python or Erlang uses its
libraries. That version then stops working. Compile all versions again before
you delete an old link.

## Tests

The tests do not change your home directory. Run them from the top folder of the
repository, for example `bash tests/apply-test.sh`.

| Test                           | Purpose                                                                                                      |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------ |
| `tests/configurations-test.sh` | Makes sure that Nix accepts the configuration for a Mac workstation, a Linux workstation, and a Linux server |
| `tests/apply-test.sh`          | Tests `apply.sh`                                                                                             |
| `tests/merge-json-test.sh`     | Tests how the two JSON files change a configuration file                                                     |
| `tests/bootstrap-test.sh`      | Tests `bootstrap.sh`, which installs Nix on a new computer                                                   |
