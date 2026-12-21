# cmux portless sidebar rows (mirrors lib/cmux.zsh)
if set -q CMUX_SOCKET_PATH; and type -q cmux-portless-status
    cmux-portless-status --ensure &
    disown
end
