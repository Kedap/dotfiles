#!/usr/bin/env fish
# Pruebas de fish/functions/codex.fish con un ejecutable codex falso.
set -g root (path resolve (status dirname)/..)
set -g tmp (mktemp -d)
printf '#!/bin/sh\necho "$*"\n' >$tmp/codex
chmod +x $tmp/codex
set -gx PATH $tmp $PATH
set -g fails 0

functions -e codex
if test -f $root/fish/functions/codex.fish
    source $root/fish/functions/codex.fish
else
    echo "FALLA: no existe fish/functions/codex.fish"
    rm -rf $tmp
    exit 1
end

# check <in_tmux: si|no> <salida esperada> [argumentos...]
function check
    set -l in_tmux $argv[1]
    set -l want $argv[2]
    set -e argv[1..2]
    if test $in_tmux = si
        set -gx TMUX fake
    else
        set -e TMUX
    end
    set -l got (codex $argv)
    if test "$got" = "$want"
        echo "ok    tmux=$in_tmux [$argv]"
    else
        echo "FALLA tmux=$in_tmux [$argv]: esperado '$want', salió '$got'"
        set -g fails (math $fails + 1)
    end
end

check si --no-daemon
check si '--no-daemon hola mundo' 'hola mundo'
check si '--no-daemon -m x' -m x
check si '--no-daemon resume --last' resume --last
check si '--no-daemon fork' fork
check si 'exec ls' exec ls
check si 'login status' login status
check si '--no-daemon resume' --no-daemon resume
check si 'resume --no-daemon' resume --no-daemon
check si '--remote unix://' --remote unix://
check no resume resume

rm -rf $tmp
echo "fallos: $fails"
test $fails -eq 0
