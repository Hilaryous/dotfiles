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

set -gx EDITOR nvim
set -gx VISUAL nvim

# Homebrew (must come first so later tools are on PATH)
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv | source
else if test -x /usr/local/bin/brew
    /usr/local/bin/brew shellenv | source
end

set -gx GOPATH $HOME/go
set -gx GOBIN $GOPATH/bin
set -gx PYENV_ROOT $HOME/.pyenv
set -gx VOLTA_HOME $HOME/.volta
set -gx AWS_SESSION_TOKEN_TTL 36h

# Volta last so its node/yarn win over anything else on PATH
fish_add_path --append $GOBIN
fish_add_path --prepend $PYENV_ROOT/bin
fish_add_path --prepend $VOLTA_HOME/bin

if type -q nvim
    alias vi='nvim'
    alias vim='nvim'
    alias vimdiff="nvim -d"
end

if status --is-interactive
    type -q starship; and starship init fish | source
    type -q fzf; and fzf --fish | source
    type -q kitty; and kitty + complete setup fish | source
    type -q pyenv; and pyenv init - | source
    type -q rbenv; and rbenv init - fish | source
end

# Machine-specific overrides (gitignored); see local.fish.example
test -f $__fish_config_dir/local.fish; and source $__fish_config_dir/local.fish
