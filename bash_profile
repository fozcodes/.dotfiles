### Import aliases
source $HOME/.aliases.local
### Import functions
source $HOME/.functions.local

### Enable git completions
source ~/.git-completion.bash

### IEx history
export ERL_AFLAGS="-kernel shell_history enabled"

if [ -f $(brew --prefix)/etc/bash_completion ]; then
	. $(brew --prefix)/etc/bash_completion
fi
