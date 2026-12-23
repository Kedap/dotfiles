#!/usr/bin/env fish

# Cycles the wallpaper on an interval, picking randomly from a day or
# night subfolder of the given wallpapers directory based on the
# current local hour. An optional command replaces "caelestia wallpaper -r";
# it receives the subfolder as its last argument.

if test (count $argv) -lt 1
    echo 'Usage: ./wallpaper-cycle.fish <wallpapers-dir> [interval-seconds] [command...]'
    exit 1
end

set -l base_dir $argv[1]
set -l interval 10800
if test (count $argv) -ge 2
    set interval $argv[2]
end

set -l setter caelestia wallpaper -r
if test (count $argv) -ge 3
    set setter $argv[3..]
end

# Outlives its session otherwise, and would paint over the next one.
function session_alive
    set -q HYPRLAND_INSTANCE_SIGNATURE; or return 0
    # The first line is Hyprland's PID. After a crash the file stays, the process does not.
    set -l lock $XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.lock
    test -r $lock; and read -l pid <$lock; and kill -0 $pid 2>/dev/null
end

sleep 2

while session_alive
    set -l hour (date +%H)
    set -l period nocturno
    if test $hour -ge 8; and test $hour -lt 18
        set period diurno
    end

    $setter $base_dir/$period

    sleep $interval
end
