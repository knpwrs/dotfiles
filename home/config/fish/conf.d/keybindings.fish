# Key bindings (mirrors lib/keybindings.zsh). fish defaults to emacs mode.
if status is-interactive
    # Edit the current command line in $EDITOR
    bind ctrl-x,ctrl-e edit_command_buffer
end
