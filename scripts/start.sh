#!/bin/bash
source /home/steam/server/functions.sh

cd "$SERVER_DIR" || exit

args=(
    -userdatapath "$DATA_DIR"
)

# Network
[ -n "${IP_ADDRESS:-}" ]                                 && args+=(-dedicatedserver.IpAddress "$IP_ADDRESS")
[ -n "${GAME_PORT:-}" ]                                  && args+=(-dedicatedserver.GamePort "$GAME_PORT")
[ -n "${QUERY_PORT:-}" ]                                 && args+=(-dedicatedserver.QueryPort "$QUERY_PORT")
[ -n "${BLOB_SYNC_PORT:-}" ]                             && args+=(-dedicatedserver.BlobSyncPort "$BLOB_SYNC_PORT")
[ -n "${LAN_ONLY}" ]                                     && args+=(-dedicatedserver.LanOnly "$LAN_ONLY")
[ -n "${SKIP_NETWORK_ACCESSIBILITY_TEST}" ]              && args+=(-dedicatedserver.SkipNetworkAccessibilityTest "$SKIP_NETWORK_ACCESSIBILITY_TEST")

# Server
[ -n "${SERVER_NAME:-}" ]                                && args+=(-dedicatedserver.ServerName "$SERVER_NAME")
[ -n "${MAX_PLAYERS:-}" ]                                && args+=(-dedicatedserver.MaxPlayers "$MAX_PLAYERS")
[ -n "${SERVER_PASSWORD:-}" ]                            && args+=(-dedicatedserver.Password "$SERVER_PASSWORD")

# Game and saves
[ -n "${GAME_MODE:-}" ]                                  && args+=(-dedicatedserver.GameMode "$GAME_MODE")
[ -n "${SAVE_SLOT:-}" ]                                  && args+=(-dedicatedserver.SaveSlot "$SAVE_SLOT")
[ -n "${SAVE_MODE:-}" ]                                  && args+=(-dedicatedserver.SaveMode "$SAVE_MODE")
[ -n "${SAVE_INTERVAL:-}" ]                              && args+=(-dedicatedserver.SaveInterval "$SAVE_INTERVAL")

# Performance
[ -n "${IDLE_DAY_CYCLE_SPEED:-}" ]                       && args+=(-dedicatedserver.IdleDayCycleSpeed "$IDLE_DAY_CYCLE_SPEED")
[ -n "${IDLE_TARGET_FRAMERATE:-}" ]                      && args+=(-dedicatedserver.IdleTargetFramerate "$IDLE_TARGET_FRAMERATE")
[ -n "${ACTIVE_TARGET_FRAMERATE:-}" ]                    && args+=(-dedicatedserver.ActiveTargetFramerate "$ACTIVE_TARGET_FRAMERATE")

# Logging
[ -n "${LOG_FILES_ENABLED}" ]                            && args+=(-dedicatedserver.LogFilesEnabled "$LOG_FILES_ENABLED")
[ -n "${TIMESTAMP_LOG_FILENAMES:-}" ]                    && args+=(-dedicatedserver.TimestampLogFilenames "$TIMESTAMP_LOG_FILENAMES")
[ -n "${TIMESTAMP_LOG_ENTRIES:-}" ]                      && args+=(-dedicatedserver.TimestampLogEntries "$TIMESTAMP_LOG_ENTRIES")
[ "${VERBOSE_LOGGING:-false}" = "true" ]                 && args+=(-verboseLogging)

exec xvfb-run --auto-servernum wine "${SERVER_DIR}/SonsOfTheForestDS.exe" "${args[@]}"