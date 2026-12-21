# worktrunk shell integration (mirrors the zshrc block)
if type -q wt
    wt config shell init fish | source
end

# Worktrunk abbreviations (mirrors lib/git.zsh)
abbr --add wts 'wt switch'
abbr --add wtc 'wt switch --create'
abbr --add wtcm 'wt switch --create --base origin/main'
abbr --add wtss 'wt switch -'
abbr --add wtls 'wt list'
abbr --add wtrm 'wt remove'
abbr --add wtrk 'wt remove --no-delete-branch'
abbr --add wtrf 'wt remove --force --force-delete'
