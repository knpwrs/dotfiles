# Query/use custom command for `git`.
zstyle -s ":vcs_info:git:*:-all-" "command" _local_git_cmd
: ${_local_git_cmd:=git}

function current_branch() {
  git branch --show-current
}

function git_main_branch() {
  command git rev-parse --git-dir &>/dev/null || return
  local branch
  for branch in main trunk kyrios; do
    if command git show-ref -q --verify refs/heads/$branch; then
      echo $branch
      return
    fi
  done
  # No local main branch: use the remote's default branch (origin/HEAD) if known
  branch=$(command git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
  if [[ -n $branch ]]; then
    echo ${branch#origin/}
    return
  fi
  echo master
}

alias g='git'
alias ga='git add'
alias gaa='git add --all'
alias gap='git add -p'
alias gb='git branch'
alias gbd='git branch -D'
alias gbm='git branch -m'
alias gbsrm='git bisect reset $(git_main_branch)'
alias gbs='git bisect'
alias gbsb='git bisect bad'
alias gbsg='git bisect good'
alias gbsr='git bisect reset'
alias gbss='git bisect start'
alias gc='git commit -v'
alias gc!='git commit -v --amend'
alias gca='git commit -v -a'
alias gca!='git commit -v -a --amend'
alias gcanv!='git commit -v -a --amend --no-verify'
alias gcan!='git commit -v -a -s --no-edit --amend'
alias gcannv!='git commit -v -a -s --no-edit --amend'
alias gcb='git checkout -b'
alias gcbb='git checkout -'
alias gcm='git checkout $(git_main_branch)'
alias gco='git checkout'
alias gcod='git checkout -- .'
alias gcoo='git checkout -'
alias gd='git diff'
alias gds='git diff --staged'
alias gdt='git difftool'
alias gfa='git fetch --all --prune'
alias gfr='git fetch --all && git reset --hard @{upstream}'
ggf() {
  [[ "$#" != 1 ]] && b="$(current_branch)"
  git push --force-with-lease origin "${b:=$1}"
}
compdef _git ggf=git-checkout
ggf!() {
  [[ "$#" != 1 ]] && b="$(current_branch)"
  git push --force origin "${b:=$1}"
}
compdef _git ggf!=git-checkout
ggl() {
  [[ "$#" != 1 ]] && local b="$(current_branch)"
  git pull origin "${b:=$1}" "${*[2,-1]}"
}
compdef _git ggl=git-checkout
alias ggpull='ggl'
ggp() {
if [[ "$#" != 0 ]] && [[ "$#" != 1 ]]; then
  git push -u origin "${*}"
else
  [[ "$#" == 0 ]] && local b="$(current_branch)"
  git push -u origin "${b:=$1}"
fi
}
compdef _git ggp=git-checkout
alias ggpush='ggp'
compdef _git ggpush=git-checkout

# Clone a GitHub repo and cd into it: ghcd <user/repo> [dir]
function ghcd() {
  glcd "git@github.com:$1" $2
}

# Clone a GitHub repo: ghone <user/repo> [dir]
function ghone() {
  git clone "git@github.com:$1" ${@:2}
}

alias ginit='git init'

function gicd() {
  git init $1 && cd $1
}

alias gl='git pull'

# Clone a repo and cd into it: glcd <url> [dir]
function glcd() {
  local target=${2:-$(basename -s .git $1)}
  git clone $1 $target && cd $target
}

alias globber='git reset --hard && git clean -dfx -e "*.ignore.*"'
alias glol="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
alias glone='git clone'
alias glrb='git pull --rebase'
alias glrbm='git pull --rebase origin $(git_main_branch)'
alias gm='git merge'
alias gma='git merge --abort'
alias gmnff='git merge --no-ff'
alias gmt='git mergetool --no-prompt'
alias gmtv='git mergetool --no-prompt --tool=vimdiff'
alias gount='git --no-pager shortlog -sn'
compdef gount=git
alias gp='git push'
alias grb='git rebase'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias groot='cd "$(git rev-parse --show-toplevel)"'
alias gsh='git show @'
alias gst='git status'
alias gsta='git stash'
alias gstaa='git stash apply'
alias gstc='git stash clear'
alias gstd='git stash drop'
alias gstl='git stash list'
alias gstp='git stash pop'
alias gsts='git stash show --text'
alias gunwip='git log -n 1 | grep -q -c "WIP:" && git reset HEAD~1'
alias gwip='git add -A; git rm $(git ls-files --deleted) 2> /dev/null; git commit --no-verify -t "$DOTLIB/gwip.template"'
alias gg='cd "$(git worktree list --porcelain | sed -n "1s/^worktree //p")"'
alias lg='lazygit'
alias zap='gc -am ":zap:";gp'

# Extract ticket number from branch name (e.g., OSC-11584 from ken/osc-11584-description)
function git_ticket() {
  local branch=$(current_branch)
  echo $branch | grep -ioE '[A-Z]+-[0-9]+' | head -1 | tr '[:lower:]' '[:upper:]'
}

# Commit with ticket number prefix
function gct() {
  local ticket=$(git_ticket)
  if [[ -n "$ticket" ]]; then
    git commit -v -e -m "${ticket}: " "$@"
  else
    echo "No ticket found in branch name"
    return 1
  fi
}

alias gct!='gct --amend'
alias gcta!='gct -a --amend'
alias gcta='gct -a'

# Count lines of code in a git repository
# Requires tokei crate to be installed
gloc() {
  tmp=$(mktemp -u)
  git clone --depth 1 $1 $tmp
  tokei --sort code $tmp
  rm -rf $tmp
}
# Count lines of code in a github repository
ghoc() {
  gloc https://github.com/$1
}

# Interactive git restore (file)
frf() {
  git diff --name-only "$@" |
  fzf --ansi --multi --reverse \
    --preview "git diff --color=always -- {} | bat --style=plain --color=always" \
    --bind "ctrl-d:preview-down,ctrl-u:preview-up" |
  xargs -I {} git restore {} && git status --short
}

# Interactive git switch (branch)
fsb() {
  local selected
  selected=$(git branch --all |
    grep -v HEAD |
    sed 's/^[* ]*//' |
    sed 's/^  //' |
    fzf --reverse \
      --preview "git log --color=always --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit {}" \
      --bind "ctrl-d:preview-down,ctrl-u:preview-up")

  [ -z "$selected" ] && return

  # Check if it's a remote branch
  if echo "$selected" | grep -q '^remotes/origin/'; then
    local branch_name=$(echo "$selected" | sed 's#^remotes/origin/##')
    # Check if local branch already exists
    if git show-ref --verify --quiet "refs/heads/$branch_name"; then
      git switch "$branch_name"
    else
      # Create new local branch tracking the remote
      git switch -c "$branch_name" --track "origin/$branch_name"
    fi
  else
    git switch "$selected"
  fi
}

# gh aliases
alias ghpc='gh pr checkout'
alias ghpra='gh pr review --approve'
alias ghs='gh stack'
alias ghsa='gh stack add'
alias ghsb='gh stack bottom'
alias ghsc='gh stack checkout'
alias ghsi='gh stack init'
alias ghsj='gh stack down'
alias ghsk='gh stack up'
alias ghsm='gh stack modify'
alias ghsp='gh stack push'
alias ghsr='gh stack rebase'
alias ghss='gh stack sync'
alias ghst='gh stack top'
alias ghsu='gh stack submit'
alias ghsv='gh stack view'
alias ghsw='gh stack switch'

# Worktrunk aliases
alias wts='wt switch'
alias wtc='wt switch --create'
alias wtcm='wt switch --create --base origin/main'
alias wtss='wt switch -'
alias wtls='wt list'
alias wtrm='wt remove'
alias wtrk='wt remove --no-delete-branch'
alias wtrf='wt remove --force --force-delete'
