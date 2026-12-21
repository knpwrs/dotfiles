# rbenv (mirrors lib/rbenv.zsh)
if type -q rbenv
    status --is-interactive; and rbenv init - fish | source
end
