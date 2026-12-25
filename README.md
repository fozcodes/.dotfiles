## Meez dotfiles

Home Manager links these files into the home directory. See
[nix/README.md](nix/README.md).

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
