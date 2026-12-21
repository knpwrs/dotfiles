# fzf integration (pairs with FZF_* env vars in env.fish)
# zsh sources ~/.fzf.zsh; fish's equivalent is bundled with the junegunn/fzf
# homebrew install and is typically loaded via `fzf --fish`.
if status is-interactive; and type -q fzf
    fzf --fish | source
end
