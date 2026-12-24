<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/sons-of-the-forest-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/sons-of-the-forest-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/sons-of-the-forest-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/sons-of-the-forest-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/sons-of-the-forest-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/sons-of-the-forest-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/sons-of-the-forest-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/sons-of-the-forest-server-docker)

Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Sons of the Forest server hosting free for 2 days!](https://indifferentbroccoli.com/sotf-server-hosting)

## Sons of the Forest Dedicated Server Docker

A Docker container for running a Sons of the Forest dedicated server. Server files are downloaded with [DepotDownloader](https://github.com/SteamRE/DepotDownloader).

## Server Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| CPU      | 4cores  | 6+cores     |
| RAM      | 8GB     | 16+GB       |
| Storage  | 12GB    | 30+GB       |

## How to use

Copy the .env.example file to a new file called .env. Then use either `docker compose` or `docker run`

> [!IMPORTANT]
> The server runs as user and group 1000, not root. The folder you mount must be owned by that user, for example `sudo chown -R 1000:1000 ./sons-of-the-forest`.
> To use a different id, set `user: "1001:1001"` in docker compose or `--user 1001:1001` with docker run, and give your folder to that id instead.

### Docker compose

```yaml
services:
  sons-of-the-forest:
    platform: linux/amd64
    image: indifferentbroccoli/sons-of-the-forest-server-docker
    restart: unless-stopped
    container_name: sons-of-the-forest
    stop_grace_period: 90s
    ports:
      - 8766:8766/udp
      - 27016:27016/udp
      - 9700:9700/udp
    env_file:
      - .env
    volumes:
      - ./sons-of-the-forest:/home/steam/sons-of-the-forest
```

Then run:

```bash
docker compose up -d
```

### Docker Run

```bash
docker run -d \
    --restart unless-stopped \
    --platform linux/amd64 \
    --name sons-of-the-forest \
    --stop-timeout 90 \
    -p 8766:8766/udp \
    -p 27016:27016/udp \
    -p 9700:9700/udp \
    --env-file .env \
    -v ./sons-of-the-forest:/home/steam/sons-of-the-forest \
    indifferentbroccoli/sons-of-the-forest-server-docker
```

## Environment Variables

| Variable                        | Default                                        | Info                                                                                                   |
|---------------------------------|------------------------------------------------|--------------------------------------------------------------------------------------------------------|
| SERVER_NAME                     | Indifferent Broccoli SotF Server               | Name shown in the server browser.                                                                      |
| SERVER_PASSWORD                 |                                                | Password required to join, up to 40 characters. If blank, the config file's password is used.          |
| MAX_PLAYERS                     | 8                                              | Maximum number of players (1-8).                                                                       |
| UPDATE_ON_START                 | false                                          | Checks for and installs server updates on start if true.                                               |
| BACKUPS_TO_KEEP                 | 5                                              | Number of old backups to keep.                                                                         |
| IP_ADDRESS                      | 0.0.0.0                                        | IP the server binds to inside the container, not your public IP. Most setups should not change this.   |
| GAME_PORT                       | 8766                                           | Game port (UDP), used for direct connect. Must match the published port.                               |
| QUERY_PORT                      | 27016                                          | Query port (UDP), used by the server browser. Must match the published port.                           |
| BLOB_SYNC_PORT                  | 9700                                           | Blob sync port (UDP). Must match the published port.                                                   |
| LAN_ONLY                        | false                                          | Only makes the server available on the local network if true.                                          |
| SKIP_NETWORK_ACCESSIBILITY_TEST | true                                           | Skips the public port test on start. The test can hang if DNS filtering is in use.                     |
| GAME_MODE                       |                                                | Normal, Hard, HardSurvival, Peaceful, Creative or Custom. Only used when a save is first created.      |
| SAVE_SLOT                       |                                                | Save slot to load, 1 or higher. Changing this doesn't delete the old save. Game default: 1             |
| SAVE_MODE                       |                                                | Continue or New. **New overwrites the save slot on every restart.** Game default: Continue             |
| SAVE_INTERVAL                   |                                                | Seconds between autosaves. Game default: 600                                                           |
| IDLE_DAY_CYCLE_SPEED            |                                                | Speed of the day cycle while the server is empty (0.0-1.0). Game default: 0.0                          |
| IDLE_TARGET_FRAMERATE           |                                                | Server framerate while empty, 1 or higher. Game default: 5                                             |
| ACTIVE_TARGET_FRAMERATE         |                                                | Server framerate with players online, 10 or higher. Game default: 60                                   |
| LOG_FILES_ENABLED               | false                                          | Writes logs to files if true.                                                                          |
| TIMESTAMP_LOG_FILENAMES         | true                                           | Adds timestamps to log file names.                                                                     |
| TIMESTAMP_LOG_ENTRIES           | true                                           | Adds timestamps to log entries.                                                                        |
| VERBOSE_LOGGING                 | false                                          | Enables more detailed logs if true.                                                                    |
| ENABLE_REDLOADER                | false                                          | Installs and loads RedLoader for mods if true. Experimental.                                           |
| REDLOADER_VERSION               | 0.7.3                                          | RedLoader version to install. 0.8.0 and newer are reported to freeze on Wine servers.                  |

## Server Settings

Settings can be edited in `./sons-of-the-forest/server-data/dedicatedserver.cfg`. Any value set in the `.env` takes priority over the config file.

## Mods

Set `ENABLE_REDLOADER=true` to install the RedLoader version given in `REDLOADER_VERSION`. To disable it, unset `ENABLE_REDLOADER` or set it to `false`. Your mods will not be deleted.

Mods must be downloaded manually and placed in `./sons-of-the-forest/server-files/Mods`.

## Backups

Automated backups are created on start using tar and saved to ./sons-of-the-forest/backups.

## Port Forwarding

Forward the following ports to your server:

* `8766/udp` - Game port
* `27016/udp` - Query port
* `9700/udp` - Blob Sync port

## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/sons-of-the-forest-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
