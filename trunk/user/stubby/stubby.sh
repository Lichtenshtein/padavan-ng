#!/bin/sh

STUBBY_BIN="/usr/sbin/stubby"
STUBBY_CONFIG="/etc/storage/stubby/stubby.yml"
PID_FILE="/var/run/stubby.pid"

LISTEN_ADDR="127.0.0.1"
LISTEN_PORT="$(nvram get stubby_listen_port)"

# 0: 127.0.0.1; 1: lan_ipaddr; 2: 0.0.0.0
LISTEN_MODE="$(nvram get stubby_listen_mode)"

STUBBY_ROUND_ROBIN="$(nvram get stubby_round_robin)"

# 0,1: Strict; 2,3: Opportunistic
STUBBY_MODE="$(nvram get stubby_mode)"

STUBBY_OPTIONS="$(nvram get stubby_opt)"

# --- Safe defaults if the old NVRAM does not already have these variables ---
[ -z "$LISTEN_PORT" ] && LISTEN_PORT="65054"
[ -z "$STUBBY_ROUND_ROBIN" ] && STUBBY_ROUND_ROBIN="1"
[ -z "$STUBBY_MODE" ] && STUBBY_MODE="0" # Default Strict TLS

log()
{
    [ -n "$*" ] || return
    echo "$@"
    local pid
    [ -f "$PID_FILE" ] && pid="[$(cat "$PID_FILE" 2>/dev/null)]"
    logger -t "stubby$pid" "$@"
}

error()
{
    log "error: $@"
    exit 1
}

make_config()
{
    local tls_auth="GETDNS_AUTHENTICATION_NONE"
    local dns_transport="  - GETDNS_TRANSPORT_TLS
  - GETDNS_TRANSPORT_UDP
  - GETDNS_TRANSPORT_TCP"

    case "$STUBBY_MODE" in
        0|1)
            tls_auth="GETDNS_AUTHENTICATION_REQUIRED"
            dns_transport="  - GETDNS_TRANSPORT_TLS"
        ;;
    esac

    case "$LISTEN_MODE" in
        1) LISTEN_ADDR="$(nvram get lan_ipaddr_t)" ;;
        2) LISTEN_ADDR="0.0.0.0" ;;
    esac
    
    [ -z "$LISTEN_ADDR" ] && LISTEN_ADDR="$(nvram get lan_ipaddr)"

    mkdir -p $(dirname "$STUBBY_CONFIG")
    cat << EOF > $STUBBY_CONFIG
resolution_type: GETDNS_RESOLUTION_STUB
tls_query_padding_blocksize: 128
edns_client_subnet_private : 1
idle_timeout: 10000
round_robin_upstreams: $STUBBY_ROUND_ROBIN
tls_authentication: $tls_auth
dns_transport_list:
$dns_transport
listen_addresses:
  - $LISTEN_ADDR@$LISTEN_PORT
####### DNSSEC SETTINGS ######
# dnssec_return_status: GETDNS_EXTENSION_TRUE
# dnssec_return_only_secure: GETDNS_EXTENSION_TRUE
# trust_anchors_backoff_time: 2500
# appdata_dir: "/var/lib/stubby"
#######  UPSTREAMS  ######
upstream_recursive_servers:
####### IPv4 addresses ######
## Cloudflare
#  - address_data: 1.1.1.1
#    tls_auth_name: "cloudflare-dns.com"
#  - address_data: 1.0.0.1
#    tls_auth_name: "cloudflare-dns.com"
## Google
#  - address_data: 8.8.8.8
#    tls_auth_name: "dns.google"
#  - address_data: 8.8.4.4
#    tls_auth_name: "dns.google"
EOF

    unset STUBBY_RESOLVERS
    make_config_servers()
    {
        [ -n "$1" ] || return
        [ -n "$2" ] || return

        port=""
        echo "  - address_data: $2" >> $STUBBY_CONFIG
        echo "    tls_auth_name: $1" >> $STUBBY_CONFIG
        [ -n "$3" ] && echo "    tls_port: $3" >> $STUBBY_CONFIG

        [ -n "$STUBBY_RESOLVERS" ] \
            && STUBBY_RESOLVERS=$(echo "$STUBBY_RESOLVERS, $1${3:+:$3}") \
            || STUBBY_RESOLVERS="$1${3:+:$3}"
    }

    local check_empty=0
    for i in 0 1 2 3; do
        local s_name="$(nvram get stubby_server$i | tr -d ' ')"
        local s_ip="$(nvram get stubby_server_ip$i | tr -d ' ')"
        local s_port="$(nvram get stubby_server_port$i | tr -d ' ')"
        if [ -n "$s_name" ] && [ -n "$s_ip" ] && [ -n "$s_port" ]; then
            make_config_servers "$s_name" "$s_ip" "$s_port"
            check_empty=1
        fi
    done

    # If there were no servers in NVRAM at all (first launch), write the default Cloudflare so as not to break the start
    if [ "$check_empty" -eq 0 ]; then
        make_config_servers "cloudflare-dns.com" "1.1.1.1"
        make_config_servers "cloudflare-dns.com" "1.0.0.1"
    fi
}

start_service()
{
    if pgrep -x "$(basename "$STUBBY_BIN")" >/dev/null 2>&1; then
        pgrep -x "$(basename "$STUBBY_BIN")" > "$PID_FILE"
        echo "already running"
        return
    fi
    rm -f "$PID_FILE"

    make_config

    # Syntax check before running
    local res=$($STUBBY_BIN -i 2>&1 | grep -o "Error parsing config file")
    if [ "$res" ]; then
        error "failed to start: $res"
    else
        # Run in background (-g daemon mode)
        $STUBBY_BIN -g $STUBBY_OPTIONS
        sleep 1
        if pgrep -x "$(basename "$STUBBY_BIN")" >/dev/null 2>&1; then
            pgrep -x "stubby" > "$PID_FILE"
            log "started, version $($STUBBY_BIN -V | awk '{print $2}'), listening on $LISTEN_ADDR:$LISTEN_PORT"
            [ "$STUBBY_RESOLVERS" ] && log "resolvers: $STUBBY_RESOLVERS"
        else
            error "failed to start (check system log or time sync)"
        fi
    fi
}

stop_service()
{
    killall -q -SIGKILL $(basename "$STUBBY_BIN") && log "stopped"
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
