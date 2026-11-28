function codex --wraps=codex --description 'Codex; dentro de tmux sin daemon, para que sus hooks sepan en qué pane están'
    # El daemon compartido ejecuta los hooks sin TMUX_PANE y tmux-agent no
    # puede saber qué pane es. Los subcomandos de abajo pasan sin cambios.
    set -l otros agents exec e review login logout mcp plugin app-server remote-control \
        completion update doctor sandbox debug apply a queue archive delete \
        migrate-rollouts migrate-nfs-db unarchive cloud exec-server features help

    if not set -q TMUX
        or contains -- --no-daemon $argv
        or contains -- --remote $argv
        or string match -q -- '--remote=*' $argv
        or contains -- "$argv[1]" $otros
        command codex $argv
    else
        command codex --no-daemon $argv
    end
end
