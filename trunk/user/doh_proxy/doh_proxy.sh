#!/bin/sh

DOH_BIN="/usr/sbin/https_dns_proxy"
PID_FILE="/var/run/https_dns_proxy.pid"

LISTEN_ADDR="127.0.0.1"
LISTEN_PORT="$(nvram get doh_listen_port)"
BOOTSTRAP_DNS="$(nvram get doh_bootstrap_dns)"
QUIC="$(nvram get doh_quic)"

# 0: standalone; 1: with dnsmasq
DOH_MODE="$(nvram get doh_mode)"

# 0: 127.0.0.1; 1: lan_ipaddr; 2: 0.0.0.0
LISTEN_MODE="$(nvram get doh_listen_mode)"

# If the port is not specified in NVRAM, use the default port hadzhioglu
[ -z "$LISTEN_PORT" ] && LISTEN_PORT=65055

log()
{
    [ -n "$*" ] || return
    echo "$@"
    logger -t "https_dns_proxy" "$@"
}

error()
{
    log "error: $@"
    exit 1
}

start_service()
{
    if [ -f "$PID_FILE" ]; then
        echo "already running"
        return
    fi

    case "$LISTEN_MODE" in
        1) LISTEN_ADDR="$(nvram get lan_ipaddr_t)" ;;
        2) LISTEN_ADDR="0.0.0.0" ;;
    esac

    # If lan_ipaddr_t is empty (this happens at startup), take the usual lan_ipaddr
    [ -z "$LISTEN_ADDR" ] && LISTEN_ADDR="$(nvram get lan_ipaddr)"

    start_doh()
    {
        [ "$2" ] || return
        local bootstrap=""
        [ "$BOOTSTRAP_DNS" ] && bootstrap="-b $BOOTSTRAP_DNS"
        local q=""
        [ "$QUIC" = 1 ] && q="-q"

        local res=$($DOH_BIN -p $1 -r $2 $bootstrap -a "$LISTEN_ADDR" $q -u nobody -g nogroup -4 -d)
        if pgrep -f "$DOH_BIN -p $1 " 2>&1 >/dev/null; then
            [ ! -f "$PID_FILE" ] && log "started, version $($DOH_BIN -V)"
            log "resolver $2, listening on $LISTEN_ADDR:$1"
            touch "$PID_FILE"
        else
            log "resolver $2 failed to start: $res"
        fi
    }

    # The loop has been modified to accommodate the hadzhioglu variables (from 1 to 4).
    for i in 1 2 3 4; do
        local server_url="$(nvram get doh_server$i)"
        if [ -n "$server_url" ]; then
            # Calculate the port: for i=1 there will be $LISTEN_PORT, for i=2 there will be $LISTEN_PORT+1, etc.
            local current_port=$(($LISTEN_PORT + $i - 1))
            start_doh $current_port "$server_url"
        fi
    done

    [ ! -f "$PID_FILE" ] && error "failed to start"
}

stop_service()
{
    killall -q -SIGKILL $(basename "$DOH_BIN") && log "stopped"
    rm -f "$PID_FILE"
}

case "$1" in
    start)
        start_service
    ;;

    stop)
        stop_service
    ;;

    restart)
        stop_service
        start_service
    ;;

    *)
        echo "Usage: $0 {start|stop|restart}"
        exit 1
    ;;
esac

exit 0
