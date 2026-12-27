# Move a computer from rcm to Home Manager

rcm is the tool that made the links before Home Manager. Use this procedure on a
computer that still has links from rcm. If the computer is new, use the procedure in
[README.md](../README.md) instead.

`./apply.sh --replace-old-links` replaces a link from rcm only if the new
configuration uses the same path. Other links stay, for example `~/.vimrc`. They point
to files that are no longer in the repository. Step 13 finds them.

## Before you update the repository

1. Find the changes that are only on this computer:

   ```sh
   cd ~/.dotfiles
   git status --short --ignored
   ```

2. Commit or copy the changes that you want to keep.
3. Copy the configuration of Claude and Pi. The new repository does not have these two
   files.

   ```sh
   mkdir -p ~/dotfiles-backup
   cp -L ~/.claude/settings.json ~/dotfiles-backup/claude-settings.json
   cp -L ~/.pi/agent/settings.json ~/dotfiles-backup/pi-settings.json
   ```

## Update and apply

After step 4, the old links do not work until you complete step 10. Keep the same
terminal open. Do not run `rcup`, because it can make links to incorrect files.

4. Update the repository:

   ```sh
   git switch main
   git pull
   ```

5. Move the private files to their new folders. Git ignores these files, so it does not
   move them. A computer can have only some of them.

   | Old path                         | New path                                |
   | -------------------------------- | --------------------------------------- |
   | `gitconfig.private`              | `programs/git/gitconfig.private`        |
   | `config/fish/conf.d/`            | `programs/fish/conf.d/`                 |
   | `config/nvim/lua/local_pyright.lua` | `programs/neovim/lua/local_pyright.lua` |

6. Run `./bootstrap.sh`. The script makes the file `machine.toml` and stops.
7. Edit `machine.toml`. The file explains each value.
8. Run `./bootstrap.sh` again. The script installs Nix. Then it shows the links from
   rcm and stops.
9. If the script also shows files that Home Manager did not make, move each file to a
   different location.
10. Replace the links:

    ```sh
    ./apply.sh --replace-old-links
    ```

    The script moves the old links to a backup folder in `~/.local/state/dotfiles/`.
    Then it applies the configuration.

11. Open a new terminal. Make sure that Fish, Git, and Neovim work.
12. If Claude or Pi does not have a value that you need, copy the value from
    `~/dotfiles-backup`.

## Remove the links that remain

13. Find the links. This command can take some minutes.

    ```sh
    /usr/bin/find ~ \( -path ~/.dotfiles -o -path ~/.Trash -o -path ~/.local/state/dotfiles \) -prune \
      -o -type l -lname "$HOME/.dotfiles/*" -print 2>/dev/null
    ```

14. Read the list. If you made one of the links yourself and it still works, keep it.
15. Remove each other link with `rm`. If you want to remove all of them, run this
    command:

    ```sh
    /usr/bin/find ~ \( -path ~/.dotfiles -o -path ~/.Trash -o -path ~/.local/state/dotfiles \) -prune \
      -o -type l -lname "$HOME/.dotfiles/*" -exec rm {} + 2>/dev/null
    ```

    The command removes only the links. It does not remove the files that they point to.
    Do not use `-delete` in this command. With `-delete`, `find` also searches the
    three folders that it must skip.

16. Run the command in step 13 again. The cleanup is complete when it shows no links.
17. Remove rcm:

    ```sh
    brew uninstall rcm
    ```
