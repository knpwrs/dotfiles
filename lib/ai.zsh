if [[ -x "$HOME/.claude/local/claude" ]]; then
  alias claude="$HOME/.claude/local/claude"
fi

alias c='claude'
alias yodex='codex --dangerously-bypass-approvals-and-sandbox'

# Start claude with a skill, e.g. `cwt ABC-123`
cwt() { claude "/work-ticket${*:+ $*}"; }
cws() { claude "/work-stack${*:+ $*}"; }
cwf() { claude "/work-feature${*:+ $*}"; }
crp() { claude "/review-pr${*:+ $*}"; }
cbp() { claude "/babysit-pr${*:+ $*}"; }

# Resume a claude session, e.g. `ccr`, `ccr <session-id>`, `ccr --chrome`
ccr() { claude --resume "$@"; }
