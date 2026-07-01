#!/bin/bash

get_layout() {
    swaymsg -t get_inputs | grep -m 1 "xkb_active_layout_name" | sed 's/.*: "\(.*\)".*/\1/' | sed 's/English (US)/Us/I; s/Russian/Ru/I'
}

get_vol() {
    vol=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '[0-9]+(?=%)' | head -n 1)
    is_muted=$(pactl get-sink-mute @DEFAULT_SINK@ | grep -c "yes")
    [ "$is_muted" -gt 0 ] && echo "Muted" || echo "${vol}%"
}

get_bat() {
    cap=$(cat /sys/class/power_supply/BAT1/capacity 2>/dev/null || echo "0")
    stat=$(cat /sys/class/power_supply/BAT1/status 2>/dev/null || echo "N/A")
    
    case $stat in
        "Charging")    ;;
        "Discharging") ;;
        "Full")        ;;
        *)             ;;
    esac
    
    echo "$cap% ($stat)"
}

get_wifi() {
    interface=$(ls /sys/class/net | grep ^wl | head -n 1)
    if ip route get 8.8.8.8 2>/dev/null | grep -q "$interface"; then
        echo "Online"
    else
        echo "Offline"
    fi
}

while true; do
    echo " K: $(get_layout) | V: $(get_vol) | N: $(get_wifi) | B: $(get_bat) | D: $(date +'%d.%m.%Y | T: %H:%M') "
    
    sleep 1 & wait $!
done

