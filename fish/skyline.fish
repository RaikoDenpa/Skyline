status is-interactive; or return

fish_add_path ~/.local/bin
set -gx EDITOR (command -q code; and echo "code --wait"; or echo nano)
set -gx BAT_THEME ansi
set -gx FZF_DEFAULT_OPTS "--color=fg:#a59fbd,bg:-1,hl:#79b5f5,fg+:#e4e0f6,bg+:#37334a,hl+:#79b5f5,prompt:#c3a2f2,pointer:#f0a8d8,info:#7d7796,border:#595475"

set -g fish_color_normal e4e0f6
set -g fish_color_command c3a2f2
set -g fish_color_param e4e0f6
set -g fish_color_option 79b5f5
set -g fish_color_quote f0a8d8
set -g fish_color_redirection 79b5f5
set -g fish_color_error f2688f
set -g fish_color_comment 7d7796
set -g fish_color_autosuggestion 595475
set -g fish_color_valid_path --underline

if command -q eza
    alias ls "eza --group-directories-first"
    alias ll "eza -l --git --group-directories-first"
    alias la "eza -la --git --group-directories-first"
    alias tree "eza --tree"
end
command -q zoxide; and zoxide init fish | source
command -q fzf; and fzf --fish | source

abbr -a gs git status
abbr -a gd git diff
abbr -a gp git pull
abbr -a .. cd ..

function fetch --description "fastfetch, with the picture where the terminal can draw it"
    if test "$TERM" = xterm-kitty; and not set -q SSH_TTY
        fastfetch $argv
    else
        fastfetch --logo-type small $argv
    end
end

function fish_greeting
    test "$TERM" = xterm-kitty; and test $COLUMNS -ge 95; and test $LINES -ge 20; and command -q fastfetch; and fetch
end

function fish_prompt
    set -l last $status
    set -g __fish_git_prompt_showdirtystate 1
    set -l mark c3a2f2
    test $last -ne 0; and set mark f2688f
    echo -ns (set_color 79b5f5) (prompt_pwd) (set_color 7d7796) (fish_git_prompt " %s") \n (set_color $mark) "› " (set_color normal)
end
