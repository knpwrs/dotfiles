function glcd --description 'Clone a repo (url) and cd into it'
    set -l target $argv[2]
    if test -z "$target"
        set target (basename -s .git $argv[1])
    end
    git clone $argv[1] $target; and cd $target
end
