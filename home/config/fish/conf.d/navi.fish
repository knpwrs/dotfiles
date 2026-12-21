# navi (mirrors lib/navi.zsh)
if type -q navi
    set -gx NAVI_FZF_OVERRIDES_VAR '--no-exact'
    if status is-interactive; and not set -q ZELLIJ
        navi widget fish | source
        # Move the widget from ctrl-g to ctrl-space, as zsh does
        bind --erase ctrl-g
        bind --erase --mode insert ctrl-g
        bind ctrl-space _navi_smart_replace
        bind --mode insert ctrl-space _navi_smart_replace
    end
end
