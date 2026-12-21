function gg --description 'cd to the main worktree of the current git repo'
    set -l root (git worktree list --porcelain | string replace -rf '^worktree ' '')[1]
    or return
    cd $root
end
