function ttfb --description 'Measure TTFB / total time for a URL via curl'
    curl -o /dev/null \
        -H 'Cache-Control: no-cache' \
        -s \
        -w "Connect: %{time_connect} TTFB: %{time_starttransfer} Total: %{time_total} \n" \
        $argv[1]
end
