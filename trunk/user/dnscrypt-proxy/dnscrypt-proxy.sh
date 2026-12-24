#!/bin/sh

DNSCRYPT_BIN="/usr/sbin/dnscrypt-proxy"
PID_FILE="/var/run/dnscrypt-proxy.pid"

LISTEN_ADDR="127.0.0.1"
LISTEN_PORT="$(nvram get dnscrypt_listen_port)"

# 0: standalone; 1: with dnsmasq
DNSCRYPT_MODE="$(nvram get dnscrypt_mode)"

# 0: 127.0.0.1; 1: lan_ipaddr; 2: 0.0.0.0
LISTEN_MODE="$(nvram get dnscrypt_listen_mode)"

# Default value if NVRAM is empty
[ -z "$LISTEN_PORT" ] && LISTEN_PORT="65053"

# Options from Hadzhioglu's version
DNSCRYPT_OPT=$(nvram get dnscrypt_options)

log()
{
    [ -n "$*" ] || return
    echo "$@"
    logger -t "dnscrypt-proxy" "$@"
}

error()
{
    log "error: $@"
    exit 1
}

func_start()
{
    if [ -f "$PID_FILE" ] && pidof "$(basename "$DNSCRYPT_BIN")" >/dev/null 2>&1; then
        echo "already running"
        return
    fi
    rm -f "$PID_FILE"

    case "$LISTEN_MODE" in
        1) LISTEN_ADDR="$(nvram get lan_ipaddr_t)" ;;
        2) LISTEN_ADDR="0.0.0.0" ;;
    esac

    start_proxy()
    {
        local port="$1"
        local resolver="$2"
        [ -n "$resolver" ] || return

        local res=$($DNSCRYPT_BIN -R "$resolver" -a "$LISTEN_ADDR:$port" -u nobody -d $DNSCRYPT_OPT 2>&1)
        if pgrep -f "$DNSCRYPT_BIN -R $resolver " >/dev/null 2>&1; then
            if [ ! -f "$PID_FILE" ]; then
                local ver=$($DNSCRYPT_BIN -V 2>/dev/null | head -n1)
                log "started${ver:+ ($ver)}"
                touch "$PID_FILE"
            fi
            log "resolver $resolver, listening on $LISTEN_ADDR:$port"
        else
            log "resolver $resolver failed to start: $(echo "$res" | sed -n 's/.*\[ERROR\] //p')"
        fi
    }

    for i in 0 1 2 3; do
        start_proxy $(($LISTEN_PORT + $i)) "$(nvram get dnscrypt_resolver$i)"
    done

    [ ! -f "$PID_FILE" ] && error "failed to start"
}

func_stop()
{
    local bin_name=$(basename "$DNSCRYPT_BIN")
    if pidof "$bin_name" >/dev/null 2>&1; then
        killall -q "$bin_name"
        sleep 1
        killall -q -9 "$bin_name" 2>/dev/null
        log "stopped"
    fi
    rm -f "$PID_FILE"
}

case "$1" in
    start)
        func_start
        ;;
    stop)
        func_stop
        ;;
    restart)
        func_stop
        func_start
        ;;
    *)
        echo "Usage: $0 {start|stop|restart}"
        exit 1
        ;;
esac

exit 0
