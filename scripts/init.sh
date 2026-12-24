#!/bin/bash
source /home/steam/server/functions.sh

check_server_folder_permissions

cat /branding

backup_saves

install_or_update_server

red_loader

wine_boot

init_server

term_handler() {
    LogAction "Stopping Sons of the Forest..."

    pkill -INT -f 'SonsOfTheForestDS'

    tail --pid="$SERVER_PID" -f /dev/null 2>/dev/null
}

trap 'term_handler' TERM INT

/home/steam/server/start.sh &
SERVER_PID="$!"

wait "$SERVER_PID"