# Syntax highlighting colors (Nord)
set --global fish_color_autosuggestion 555 brblack
set --global fish_color_cancel -r
set --global fish_color_command 005fd7
set --global fish_color_comment 990000
set --global fish_color_end 009900
set --global fish_color_error ff0000
set --global fish_color_escape 00a6b2
set --global fish_color_history_current --bold
set --global fish_color_match --background=brblue
set --global fish_color_operator 00a6b2
set --global fish_color_param 00afff
set --global fish_color_quote 999900
set --global fish_color_redirection 00afff
set --global fish_color_search_match bryellow --background=brblack
set --global fish_color_selection white --bold --background=brblack
set --global fish_color_valid_path --underline
set --global fish_pager_color_description B3A06D yellow
set --global fish_pager_color_prefix white --bold --underline
set --global fish_pager_color_progress brwhite --background=cyan
set --global fish_pager_color_selected_background -r

set -Ux EDITOR nvim
set -Ux VISUAL nvim

export GOPATH=$HOME/go
export GOBIN=$GOPATH/bin
set PATH $PATH $GOBIN

if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv | source
else if test -x /usr/local/bin/brew
    /usr/local/bin/brew shellenv | source
end


export PYENV_ROOT="$HOME/.pyenv"
set PATH $PYENV_ROOT/bin $PATH

# Aliases
if type -q nvim
  alias vi='nvim'
  alias vim='nvim'
  alias vimdiff="nvim -d"
end

# Git aliases (g-prefix shortcuts; same subcommands are in ~/.gitconfig as git st, git co, etc.)
if type -q git
  alias ga='git add'
  alias gap='git add -p'
  alias gb='git branch'
  alias gc='git commit'
  alias gchead='git commit --amend -CHEAD'
  alias gco='git checkout '
  alias gcp='git cherry-pick'
  alias glod='git log --graph --pretty="%Cgreen%h%Creset%Cblue%d%Creset %Cred%an%Creset: %s"'
  alias glot='git log --no-merges --pretty=oneline --pretty="format :%h %s"'
  alias gnap='git add -N . && git add -p'
  alias gp='git push'
  alias gpr='git pull --rebase'
  alias gra='git rebase --abort'
  alias grc='git rebase --continue'
  alias gri='git rebase --interactive'
  alias gst='git status'
  alias reset-authors='git commit --amend --reset-author -C HEAD'
end

alias pg_start="brew services start postgresql@19"
alias pg_stop="brew services stop postgresql@19"

starship init fish | source

# fzf shell integration (Ctrl-T files, Ctrl-R history, Alt-C cd)
if status --is-interactive; and type -q fzf
  fzf --fish | source
end

if type -q kitty
  kitty + complete setup fish | source
end

status --is-interactive; and source (pyenv init -|psub)
status --is-interactive; and rbenv init - fish | source
set -gx VOLTA_HOME "$HOME/.volta"
set -gx PATH "$VOLTA_HOME/bin" $PATH

set -x AWS_SESSION_TOKEN_TTL 36h
