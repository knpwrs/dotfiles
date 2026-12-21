function gleep --description 'Sleep with a gum spinner'
    set -l duration $argv[1]
    test -z "$duration"; and set duration 1
    gum spin --spinner dot --title "Sleeping for $duration""s..." -- sleep $duration
end
