# Meez dotfiles

This repository has the configuration of my programs and the list of my tools.
Nix installs the tools. Home Manager, which is a program that uses Nix, connects
the configuration to the home directory.

[docs/how-it-works.md](docs/how-it-works.md) explains each part.

If the computer still has links from rcm, use
[docs/migrating-from-rcm.md](docs/migrating-from-rcm.md).

## Where to go

| To do this                                        | Go to                                                    |
| ------------------------------------------------- | -------------------------------------------------------- |
| Change the configuration of a program             | `programs/<name>/`                                       |
| Add a program that has configuration              | `programs/` for the files, and `computers/` for the list |
| Add a command-line tool that has no configuration | `packages/`                                              |
| Add a Mac app                                     | `packages/mac-apps.nix`                                  |
| Add a Mac app that Nix cannot manage              | `packages/Brewfile`                                      |
| Add a tool that Nix does not have                 | `packages/custom/`                                       |
| Change the fonts or the operating system          | `system/`                                                |
| Change what each kind of computer gets            | `computers/`                                             |
| Change only this computer                         | `machine.toml`                                           |

## Apply a change

If you edit a file that is already in `programs/`, you do not run a command. The
program can read the change immediately. For all other changes:

1. If you made a new file, run `git add` on it. Nix reads only the files that
   Git tracks.
2. In the top folder of the repository, run `./apply.sh --check`. This command
   finds conflicts and does not change your computer.
3. Run `./apply.sh`.

If the system configuration turns off the Nix build sandbox, both commands ask
for confirmation before they build. The check reads the system file, not the
running service. After you change the file, restart the Nix service.

If you change `packages/Brewfile`, run `./packages/install-homebrew-apps.sh`
instead.

## Add apps for one Mac

Add package names to `extraNixApps` or cask names to `extraBrewCasks` in that
Mac's `machine.toml`. Both lists are optional. For example:

```toml
extraNixApps = ["package-name"]
extraBrewCasks = ["cask-name"]
```

Replace the example names with the names of the apps. Nix names come from
nixpkgs-unstable. Before you add a Nix app, check its developer signature as
`packages/mac-apps.nix` explains. A Nix app with an unfree license also needs an
entry in `flake.nix`. Nix does not install an app that is also in `companyApps`.

Run `./apply.sh --check` and `./apply.sh` to install the selected Nix apps. Run
`./packages/install-homebrew-apps.sh` to install the selected casks and the
shared Homebrew apps. Removing a cask from the list does not remove the app or
its data.

## Enable the Nix build sandbox

A sandbox limits what a build can access. This procedure restarts the Nix service.
It can interrupt Nix builds in progress. To enable the sandbox without the full
setup:

1. Edit `/etc/nix/nix.conf` as an administrator. Set `sandbox = true` and
   `sandbox-fallback = false`. Preserve the other settings.
2. Restart the Nix service. On macOS, run:

   ```sh
   sudo launchctl kickstart -k system/org.nixos.nix-daemon
   ```

   On Linux with systemd, run:

   ```sh
   sudo systemctl restart nix-daemon.service
   ```

## Set up a new computer

1. Clone the repository. If macOS asks to install the command line tools,
   install them first.

   ```sh
   git clone https://github.com/fozcodes/.dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   ```

2. Run `./bootstrap.sh`. The script makes the file `machine.toml` and stops.
3. Edit `machine.toml`. The file explains each value.
4. If you need the private files, copy them from a different computer. E.g.,
   `programs/git/gitconfig.private` and `programs/pi/AGENTS-PRIVATE.md`.
5. Run `./bootstrap.sh` again. The script installs Nix and enables its build
   sandbox. It asks for your password to change the system configuration and
   restart the Nix service. Then it applies the configuration.
6. If the script shows links from rcm, run `./apply.sh --replace-old-links`. rcm
   is the tool that made the links before Home Manager.
7. If the script shows other files, move each file to a different location. Then
   run `./apply.sh`.
8. If the computer is a Mac, remove the apps that you do not want from
   `packages/Brewfile`. Then run `./packages/install-homebrew-apps.sh`.
9. Make Fish the login shell:

   ```sh
   echo "$HOME/.nix-profile/bin/fish" | sudo tee -a /etc/shells
   chsh -s "$HOME/.nix-profile/bin/fish"
   ```

10. Log out of the computer. Then log in again.
11. Make an SSH key with `ssh-keygen -t ed25519`. Then add the public key to
    GitHub.
12. Add an ASDF plugin for each language that your projects use, for example
    `asdf plugin add nodejs`.
13. Run `./programs/herdr/register-plugins.sh`. This script adds the Herdr
    plugins.
