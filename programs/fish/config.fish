###### IMPORTANT - Remember files in ./conf.d are loaded automagically #########
function fish_right_prompt
  set -l fish_color_autosuggestion
  set_color $fish_color_autosuggestion; or set_color 555
  date "+%H:%M:%S"
  set_color normal
end

# If a command exists, show it in this color. The default of Fish is no color.
set -g fish_color_command blue
set -g fish_color_keyword blue

# If this computer has Homebrew, set its variables. This does the same as `brew shellenv`.
if not set -q HOMEBREW_PREFIX
  for prefix in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew
    if test -x $prefix/bin/brew
      set -gx HOMEBREW_PREFIX $prefix
      break
    end
  end
end
if set -q HOMEBREW_PREFIX
  set -gx HOMEBREW_CELLAR "$HOMEBREW_PREFIX/Cellar"
  set -gx HOMEBREW_REPOSITORY "$HOMEBREW_PREFIX"
  fish_add_path --global --move --path "$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin"
  if test -n "$MANPATH[1]"
    set -gx MANPATH '' $MANPATH
  end
  if not set -q INFOPATH
    set INFOPATH ''
  end
  if not contains "$HOMEBREW_PREFIX/share/info" $INFOPATH
    set -gx INFOPATH "$HOMEBREW_PREFIX/share/info" $INFOPATH
  end
end

set PATH /usr/local/opt/make/libexec/gnubin $PATH
set PATH /usr/local/opt/findutils/libexec/gnubin $PATH
set PATH ~/.local/bin $PATH
set PATH ~/.rd/bin $PATH

set -gx NIX_CONFIG "extra-experimental-features = nix-command flakes"

set BREW_HOME "$HOMEBREW_PREFIX"

# Fish from Nix does not find the completions from Homebrew. This adds their folder.
if test -d "$HOMEBREW_PREFIX/share/fish/vendor_completions.d"
  set -a fish_complete_path "$HOMEBREW_PREFIX/share/fish/vendor_completions.d"
end

# Skip brew bundle's Go dumper: no Go binaries installed, and its `go` probe
# fails under brew's scrubbed PATH (asdf shim can't find `asdf`).
set -gx HOMEBREW_BUNDLE_DUMP_NO_GO 1


test -n "$BREW_HOME"; and fish_add_path -p $BREW_HOME/bin
# If Nix and Homebrew have the same tool, use the tool from Nix.
fish_add_path -p -m $HOME/.nix-profile/bin
fish_add_path -p $HOME/.asdf/shims
fish_add_path -p -m $HOME/.pi/agent/bin

# ASDF
# source $HOME/.asdf/asdf.fish
# source $HOME/.asdf/completions/asdf.fish

# aliases

alias brow='arch --x86_64 /usr/local/Homebrew/bin/brew'

alias b="bundle"
alias be="bundle exec"
alias c="clear"
alias dkrmall="docker rm (docker ps -a -q)"
alias gaac="git add .; and git commit"
alias gitcleanbranchesmaster="git branch --merged | grep -v master | xargs git branch -D"
alias gitcleanbranches="git branch --merged | rg -v main | xargs git branch -D"
alias gitreallycleanbranches="git branch | grep -v 'main' | xargs git branch -D"
alias grb="git rebase -i origin/main"
alias grbmaster="git rebase -i origin/master"
alias grbc="git rebase --continue"
alias grep="grep --color --exclude=\"*/coverage/*\" --exclude=\"*.git/*\""
alias la="lsd -la"
alias mkdir="mkdir -p"
alias npmi="npm install"
alias rst="touch tmp/restart.txt"
alias subl="/Applications/Sublime\ Text.app/Contents/SharedSupport/bin/subl"
alias tl="tmux ls"
alias nvimold='NVIM_APPNAME="nvim-old" nvim'

# Snowflake cli
fish_add_path /Applications/SnowSQL.app/Contents/MacOS/

# functions
function pi
  set -lx ASDF_NODEJS_VERSION (awk '$1 == "nodejs" { $1 = ""; sub(/^[ \t]+/, ""); print; exit }' ~/.tool-versions)

  if contains -- "$argv[1]" install remove uninstall update list config auth
    command pi $argv
  else if set -q PI_DEFAULT_MODEL; and test -n "$PI_DEFAULT_MODEL"
    command pi --model "$PI_DEFAULT_MODEL" $argv
  else
    command pi $argv
  end
end

# This was for Tmux Navigator. Let's see if we can live with out 
# function nvim
#     env SHELL=/bin/bash command nvim $argv
# end

function mkdircd
  mkdir -p $argv; and cd $argv
end

function mvd
  mkdir -p (path dirname -- $argv[-1]); and command mv $argv
end

function npms
  npm install -SE $argv
end

function npmsd
  npm install --save-dev -E $argv
end

function mixnew
  mix new $argv; and cd $argv
end

function phnew
  mix phoenix.new $argv; and cd $argv
end

function find_up
  set -l filename $argv
  set -l cwd (pwd)
  set -l dir (pwd)

  while not test "$dir" != '/'
    set version_file "$dir/$filename"

    if test -f "$version_file"
      echo $version_file; and break
    end

    builtin cd $dir/..
    set dir (pwd)
  end
  builtin cd $cwd
end

function save_your_damn_notes
  cd ~/Code/notes 
  git add .
  git commit -m "autosaving..."
  git pull --rebase 
  git push origin master
  git push origin main
end

# Kubernetes functions
function get-k8s-namespaces
  kubectl get namespaces -o json | jq -r '.items[].metadata.name'
end

function get-k8s-secret-names
  argparse 'n/namespace=' 's/secret=' -- $argv
  or return

  if not set -q _flag_namespace
    echo "Namespace not specified. Use -n or --namespace to specify the namespace."
    return 1
  end

  kubectl --namespace $_flag_namespace get pods -o json \
      | jq -r '.items[].spec.containers[].env[]?.valueFrom.secretKeyRef.name' \
      | grep -v null \
      | sort \
      | uniq
end

function get-k8s-secret-in-namespace
  argparse 'n/namespace=' 's/secret=' -- $argv
  or return

  if not set -q _flag_namespace
    echo "Namespace not specified. Use -n or --namespace to specify the namespace."
    return 1
  end
  
  if not set -q _flag_secret
    echo "Secret name not specified. Use -s or --secret to specify the namespace."
    return 1
  end

  kubectl -n "$_flag_namespace" get secret "$_flag_secret"  \
    -o go-template='{{range $k,$v := .data}}{{"### "}}{{$k}}{{"\n"}}{{$v|base64decode}}{{"\n\n"}}{{end}}' \
    2>/dev/null
end

function select-k8s-namespace
    set -l available_namespaces (get-k8s-namespaces)
    echo $available_namespaces
    echo "Please choose a namespace:"
    for index in (seq (count $available_namespaces))
      echo "$index. $available_namespaces[$index]"
    end
    echo "Pick a number: "
    read choice

    if test "$choice" -gt 0 -a "$choice" -le (count $available_namespaces)
      set selected_namespace $available_namespaces[$choice]
      echo $selected_namespace
    else
      echo "Invalid choice. Please try again."
    end
end

function select-k8s-secret
  argparse 'n/namespace=' -- $argv
  or return
  
  if set -q _flag_namespace
    set ns $_flag_namespace
    echo "Showing secrets in: $ns"
    set -l available_secrets (get-k8s-secret-names -n $ns)
    echo $available_secrets
    echo "Please choose a secret:"

    for index in (seq (count $available_secrets))
      echo "$index. $available_secrets[$index]"
    end
    read choice

    if test "$choice" -gt 0 -a "$choice" -le (count $available_secrets)
      set selected_secret $available_secrets[$choice]
      echo $selected_secret
    else
      echo "Invalid choice. Please try again."
      return 1
    end
  else
    echo "You need to pass a namespace with -n or --namespace=, please try again."
    return 1
  end
end

function show-k8s-secrets
  argparse 'h/help' 'n/namespace=' -- $argv
  or return
  
  if set -q _flag_help
    echo "Usage: show-k8s-secrets [-h|--help] [-n|--namespace NAMESPACE]"
    echo "Options:"
    echo "  -h, --help             Show this help message and exit"
    echo "  -n, --namespace        Specify the namespace to show secrets for"
    return
  end
 
  if set -q _flag_namespace
    set -l selected_namespace $_flag_namespace 
    set -l selected_secret (select-k8s-secret -n $selected_namespace)
  else
    set -l selected_namespace (select-k8s-namespace)
  end

  get-k8s-secrets-in-namespace -n $_flag_namespace -s $selected_secret
end

set -x FZF_DEFAULT_OPTS "--height 50% --reverse --preview 'bat --style=numbers --color=always --line-range :500 {}'"
set -x FZF_DEFAULT_COMMAND "rg --files"

# set iex/erlang history var
set -Ux ERL_AFLAGS "-kernel shell_history enabled"

# starship
if type -q starship
  starship init fish | source
end

direnv hook fish | source

# tabtab source for serverless package
# uninstall by removing these lines or running `tabtab uninstall serverless`
[ -f /Users/foz/.asdf/installs/nodejs/8.9.4/.npm/lib/node_modules/serverless/node_modules/tabtab/.completions/serverless.fish ]; and . /Users/foz/.asdf/installs/nodejs/8.9.4/.npm/lib/node_modules/serverless/node_modules/tabtab/.completions/serverless.fish
# tabtab source for sls package
# uninstall by removing these lines or running `tabtab uninstall sls`
[ -f /Users/foz/.asdf/installs/nodejs/8.9.4/.npm/lib/node_modules/serverless/node_modules/tabtab/.completions/sls.fish ]; and . /Users/foz/.asdf/installs/nodejs/8.9.4/.npm/lib/node_modules/serverless/node_modules/tabtab/.completions/sls.fish

# Ooof. SSL issues.
set -g fish_user_paths "$BREW_HOME/opt/libressl/bin" "/Users/foz/.bin" $fish_user_paths

set -g -x "OPENCODE_CONFIG" "$HOME/Code/.opencode.jsonc"

function fuck --description "Correct your previous console command"
  set -l fucked_up_command $history[1]
  env TF_SHELL=fish TF_ALIAS=fuck PYTHONIOENCODING=utf-8 thefuck $fucked_up_command THEFUCK_ARGUMENT_PLACEHOLDER $argv | read -l unfucked_command
  if test -n "$unfucked_command"
    eval $unfucked_command
    builtin history delete --exact --case-sensitive -- $fucked_up_command
    builtin history merge
  end
end

set -x EDITOR nvim
set -x PI_WEB_TOOLS_EXA_ENDPOINT http://127.0.0.1:8989


# opencode
fish_add_path ~/.opencode/bin
