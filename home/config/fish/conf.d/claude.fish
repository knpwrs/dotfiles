# Prefer local claude install if present (mirrors lib/ai.zsh)
if test -x "$HOME/.claude/local/claude"
    abbr --add claude "$HOME/.claude/local/claude"
end

abbr --add c claude
abbr --add yodex 'codex --dangerously-bypass-approvals-and-sandbox'

# Start claude with a skill, e.g. `cwt ABC-123`
function cwt --description 'claude /work-ticket'
    claude (string join ' ' -- /work-ticket $argv)
end

function cws --description 'claude /work-stack'
    claude (string join ' ' -- /work-stack $argv)
end

function cwf --description 'claude /work-feature'
    claude (string join ' ' -- /work-feature $argv)
end

function crp --description 'claude /review-pr'
    claude (string join ' ' -- /review-pr $argv)
end

function cbp --description 'claude /babysit-pr'
    claude (string join ' ' -- /babysit-pr $argv)
end

# Resume a claude session, e.g. `ccr`, `ccr <session-id>`, `ccr --chrome`
function ccr --description 'claude --resume'
    claude --resume $argv
end
