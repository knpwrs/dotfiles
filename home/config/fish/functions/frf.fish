function frf --description 'Interactive git restore via fzf'
    git diff --name-only $argv | \
        fzf --ansi --multi --reverse \
            --preview "git diff --color=always -- {} | bat --style=plain --color=always" \
            --bind "ctrl-d:preview-down,ctrl-u:preview-up" | \
        xargs -I {} git restore {}; and git status --short
end
