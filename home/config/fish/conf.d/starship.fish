# Starship prompt (mirrors lib/starship.zsh)
if status is-interactive; and type -q starship
    starship init fish | source
end
