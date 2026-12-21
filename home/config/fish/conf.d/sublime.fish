# Sublime Text (mirrors lib/sublime.zsh)
set -l _sublime_paths
if test (uname) = Linux
    set _sublime_paths \
        $HOME/bin/sublime_text \
        /opt/sublime_text/sublime_text \
        /usr/bin/sublime_text \
        /usr/local/bin/sublime_text \
        /usr/bin/subl
else if test (uname) = Darwin
    set _sublime_paths \
        /usr/local/bin/subl \
        "/Applications/Sublime Text.app/Contents/SharedSupport/bin/subl" \
        "/Applications/Sublime Text 3.app/Contents/SharedSupport/bin/subl" \
        "/Applications/Sublime Text 2.app/Contents/SharedSupport/bin/subl" \
        "$HOME/Applications/Sublime Text.app/Contents/SharedSupport/bin/subl" \
        "$HOME/Applications/Sublime Text 3.app/Contents/SharedSupport/bin/subl" \
        "$HOME/Applications/Sublime Text 2.app/Contents/SharedSupport/bin/subl"
end

for _p in $_sublime_paths
    if test -e "$_p"
        # Quote the path in the expansion so spaces don't break argv
        if test (uname) = Linux
            # Linux: background st and add a sudo variant (st_run/sst in zsh)
            set -g _sublime_path $_p
            function st --description 'Open in Sublime Text in the background'
                $_sublime_path $argv &>/dev/null &
                disown
            end
            function sst --description 'Open in Sublime Text as root'
                sudo $_sublime_path $argv &>/dev/null
            end
        else
            abbr --add subl "'$_p'"
            abbr --add st "'$_p'"
        end
        break
    end
end

abbr --add stt 'st .'
