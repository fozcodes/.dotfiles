# Meez dotfiles

Everything about a program is in one folder. Nix installs the tools and links the
files into the home directory.

## Where to go

| I want to | Go to |
|---|---|
| Change how a program works | `programs/<name>/` |
| Add a command-line tool | A list in `packages/` |
| Add a program with configuration | A new folder in `programs/`, and a line in `computers/` |
| Add a Mac app | `packages/mac-apps.nix`, or `packages/Brewfile` if Nix cannot manage it |
| Package a tool that Nix does not have | `packages/custom/` |
| Change fonts or system behavior | `system/` |
| Choose what a kind of computer gets | `computers/` |
| Change something on this computer only | `machine.toml` |

Then apply the change:

```sh
./apply.sh --check   # build and find conflicts only
./apply.sh           # build and apply
```

You do not have to apply a change to a file that is already linked. It takes effect
immediately. Run `git add` on each new file first, because Nix sees only files that
Git tracks.

[docs/how-it-works.md](docs/how-it-works.md) explains the parts.

## Set up a new computer

1. Clone the repository. On macOS, `git` asks to install the command line tools
   first.

   ```sh
   git clone https://github.com/fozcodes/.dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   ```

2. Run `./bootstrap.sh`. It creates `machine.toml` and stops.
3. Edit `machine.toml` for this computer.
4. Copy the private files from another computer, if you need them:
   `programs/git/gitconfig.private` and `programs/pi/AGENTS-PRIVATE.md`.
5. Run `./bootstrap.sh` again. It installs Nix and applies the configuration. If
   it finds files that Home Manager does not manage, it lists them and stops.
   If it lists only old links from rcm, run `./apply.sh --replace-old-links`.
6. On macOS, edit `packages/Brewfile` if this computer needs fewer apps, then run
   `./packages/install-homebrew-apps.sh`.
7. To use Fish as the login shell, run these commands:

   ```sh
   echo "$HOME/.nix-profile/bin/fish" | sudo tee -a /etc/shells
   chsh -s "$HOME/.nix-profile/bin/fish"
   ```

   Log out and log in again.

8. Create an SSH key and add it to GitHub:

   ```sh
   ssh-keygen -t ed25519
   ```

9. Add the ASDF plugins that your projects need. For example, run
   `asdf plugin add nodejs`.
10. Register the Herdr plugins: `./programs/herdr/register-plugins.sh`.
