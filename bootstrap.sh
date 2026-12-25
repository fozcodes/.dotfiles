#!/usr/bin/env bash

sudo softwareupdate --install-rosetta

#install brew and brews
./install_brews.sh

if [ ! -d "$HOME/.asdf" ]; then
 #install asdf for package management
 git clone https://github.com/asdf-vm/asdf.git ~/.asdf --branch v0.14.0
 echo '. "$HOME/.asdf/asdf.sh"' >> ~/.zshrc
 source ~/.zshrc
fi

# setup ssh keys (You'll need to gen one...)
mkdir -p ~/.ssh
[ -e ~/.ssh/config ] || cp ./config/ssh/config ~/.ssh/config
ssh-keygen -t rsa -b 4096 -C "ian@codeguy.io"
ssh-add -apple-use-keychain ~/.ssh/id_rsa

ssh-keygen -t ed25519 -C "ian@codeguy.io"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519

echo "Now go update your Github settings with your new SSH key (the good one!) and then press Enter to continue..."
read -r

# install erlang
asdf plugin add erlang

# install elixir
asdf plugin add elixir

# install node
asdf plugin add nodejs

# install terraform
asdf plugin add terraform

# install Lua
asdf plugin add lua

# install Python
asdf plugin add python

# install Poetry
asdf plugin add poetry


#install

# setup fonts
git clone git@github.com:powerline/fonts.git
./fonts/install.sh
rm -rf .fonts

# setup fish
grep -qF "/opt/homebrew/bin/fish" /etc/shells || echo "/opt/homebrew/bin/fish" | sudo tee -a /etc/shells
chsh -s /opt/homebrew/bin/fish
# curl -L https://get.oh-my.fish | fish
# omf install agnoster
# omf theme agnoster

# install Nix and Home Manager, then link the dotfiles
./bootstrap-nix.sh
if [ ! -f machine.toml ]; then
  cp machine.example.toml machine.toml
  "${EDITOR:-vi}" machine.toml
fi
./apply-home.sh
