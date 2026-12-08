#!/bin/sh
set -eu
umask 077

if [ "$1" = blakecoind ]; then
    data_dir="$HOME/.blakecoin"
    config="$data_dir/blakecoin.conf"
    if [ ! -e "$config" ] && [ ! -L "$config" ]; then
        tmp=$(mktemp "$data_dir/.blakecoin.conf.XXXXXX")
        trap 'rm -f "$tmp"' EXIT
        user=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')
        password=$(od -An -N32 -tx1 /dev/urandom | tr -d ' \n')
        [ "${#user}" -eq 32 ] && [ "${#password}" -eq 64 ] || exit 1
        cat > "$tmp" <<CONFIG
server=1
rpcuser=blc_$user
rpcpassword=$password
rpcport=8772
rpcbind=127.0.0.1
rpcbind=${BLC_RPC_BIND:-10.240.48.2}
rpcallowip=127.0.0.1
rpcallowip=${BLC_RPC_ALLOW_IP:-10.240.48.0/24}
port=8773
CONFIG
        ln -T "$tmp" "$config" || test -f "$config"
        rm -f "$tmp"
        trap - EXIT
    fi
fi
exec "$@"
