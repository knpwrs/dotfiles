# Prefer local claude install if present (mirrors lib/ai.zsh)
if test -x "$HOME/.claude/local/claude"
    abbr --add claude "$HOME/.claude/local/claude"
end

abbr --add c claude
abbr --add yodex 'codex --dangerously-bypass-approvals-and-sandbox'
