## Meez dotfiles

Home Manager links these files into the home directory. See
[nix/README.md](nix/README.md).

### Set up a new computer

1. Clone the repository. On macOS, `git` asks to install the command line tools
   first.

   ```sh
   git clone https://github.com/fozcodes/.dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   ```

2. Run `./bootstrap.sh`. It creates `machine.toml` and stops.
3. Edit `machine.toml` for this computer.
4. Copy the private files from another computer, if you need them:
   `gitconfig.private` and `pi/agent/AGENTS-PRIVATE.md`.
5. Run `./bootstrap.sh` again. It installs Nix and applies the configuration. If
   it finds files that Home Manager does not manage, it lists them and stops.
   If it lists only old links from rcm, run `./apply-home.sh --replace-old-links`.
6. On macOS, edit `Brewfile` if this computer needs less software, then run
   `./install_brews.sh`.
7. To use Fish as the login shell, run these commands:

   ```sh
   command -v fish | sudo tee -a /etc/shells
   chsh -s "$(command -v fish)"
   ```

8. Create an SSH key and add it to GitHub:

   ```sh
   ssh-keygen -t ed25519
   ```

9. Add the ASDF plugins that your projects need. For example, run
   `asdf plugin add nodejs`.

### Herdr

`vim-herdr-navigation` is pinned as a Git submodule under
`config/herdr/vendor/`, which deploys to `~/.config/herdr/vendor/`. After
installing Herdr and jq, initialize and link it with:

```sh
git submodule update --init --recursive
./bootstrap-herdr.sh
```

Run the script once on each computer. Herdr
keybindings live in `config/herdr/config.toml`; Neovim loads the editor side
from the pinned submodule.
