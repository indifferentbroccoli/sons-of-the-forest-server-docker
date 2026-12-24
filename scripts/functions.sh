#!/bin/bash

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

check_server_folder_permissions() {
    if [ -n "$(find "$BASE_DIR" ! -type l ! -writable -print -quit 2>/dev/null)" ]; then
        LogError "Folder $GAME_NAME is not writable by user $(id -u):$(id -g)"
        LogError "Give the folder you mounted to that user, e.g. sudo chown -R $(id -u):$(id -g) ./$GAME_NAME"
        exit 1
    fi
}

backup_saves() {
    [ -d "$DATA_DIR" ] || return 0

    LogAction "Starting Backup"
    local num_backups=${BACKUPS_TO_KEEP:-5}

    local name="backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    LogInfo "Backing up all files in $DATA_DIR"

    mkdir -p "$BACKUP_DIR"
    
    if tar -czf "$BACKUP_DIR/$name.tmp" -C "$DATA_DIR" .; then
        mv "$BACKUP_DIR/$name.tmp" "$BACKUP_DIR/$name"
    else
        rm -f "$BACKUP_DIR/$name.tmp"
        LogError "Backup Failed" >&2
        return 1
    fi

    ls -1t "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null \
        | tail -n +$((num_backups + 1)) | xargs -r rm -f
}

wine_boot() {
    if [ ! -f "$WINEPREFIX/system.reg" ]; then
        LogAction "Setting up Wine"
        wineboot --init && wineserver -w
    fi
}

is_server_installed() {
    [ -f "$SERVER_DIR/SonsOfTheForestDS.exe" ]
}

do_install_server() {
    LogAction "Installing server"

    local app_id=2465200

    local args=(
        -os windows
        -osarch 64
        -dir "${SERVER_DIR}"
        -app "${app_id}"
        -validate
    )

    LogInfo "Depot Downloader Args: ${args[*]}"

    if ! /depotdownloader/DepotDownloader "${args[@]}"; then
        LogError "Server install failed"
        return 1
    fi

    LogSuccess "Server installed"
}

install_or_update_server() {
    if [ "${UPDATE_ON_START:-false}" = "true" ] || ! is_server_installed; then
        if ! do_install_server; then
            is_server_installed || exit 1
            LogWarn "Update failed, starting the installed version"
        fi
    else
        LogWarn "UPDATE_ON_START is false, skipping server update"
    fi
}

init_server() {
  [ -f "$SERVER_DIR/steam_appid.txt" ] || printf '1326470' > "$SERVER_DIR/steam_appid.txt"
  [ -f "$DATA_DIR/dedicatedserver.cfg" ] && return 0

  LogAction "Generating Server Config"
  LogInfo "This may take a moment"
  local log pid
  log=$(mktemp)
  ./start.sh > "$log" 2>&1 &
  pid=$!

  for _ in $(seq 120); do
    grep -q 'Please restart the server' "$log" && break
    kill -0 "$pid" 2>/dev/null || break
    sleep 1
  done

  wineserver -k || true
  wait "$pid" || true

  if [ ! -f "$DATA_DIR/dedicatedserver.cfg" ]; then
    LogError "Config was not generated. Server output:"
    cat "$log"
    exit 1
  fi
  rm -f "$log"
}

red_loader() {
    REDLOADER_VERSION="${REDLOADER_VERSION:-0.7.3}"
    marker="$SERVER_DIR/.redloader-version"

    if [ "${ENABLE_REDLOADER:-}" = "true" ]; then
        if [ ! -f "$SERVER_DIR/version.dll" ] || [ "$(cat "$marker" 2>/dev/null)" != "$REDLOADER_VERSION" ]; then
            LogAction "Installing RedLoader $REDLOADER_VERSION..."
            tmp=$(mktemp -d)
            curl -fsSL -o "$tmp/RedLoader.zip" \
                "https://github.com/ToniMacaroni/RedLoader/releases/download/$REDLOADER_VERSION/RedLoader.zip" \
                || { LogError "ERROR: RedLoader download failed"; exit 1; }

            rm -rf "$SERVER_DIR/_RedLoader" "$SERVER_DIR/_Redloader"
            rm -f "$SERVER_DIR/version.dll" "$SERVER_DIR/dobby.dll" "$SERVER_DIR/doorstop_config.ini"

            unzip -qo "$tmp/RedLoader.zip" -d "$SERVER_DIR"
            mkdir -p "$SERVER_DIR/UserData"
            echo "$REDLOADER_VERSION" > "$marker"
            rm -rf "$tmp"
        fi

        mkdir -p "$SERVER_DIR/Mods"
    else
        rm -f "$SERVER_DIR/version.dll"
    fi
}