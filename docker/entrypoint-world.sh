#!/bin/bash
set -e

# Generate WorldServer.json from environment variables
cat > /app/WorldServer.json <<EOF
{
    "Urls": "http://0.0.0.0:${WORLD_HTTP_PORT:-5000}",
    "Network": {
        "Host": "0.0.0.0",
        "Port": ${WORLD_TCP_PORT:-24000},
        "Internal": {
            "Broker": "${BROKER_TYPE:-RabbitMQ}",
            "ConnectionString": "${RABBITMQ_CONNECTION_STRING:-amqp://guest:guest@rabbitmq:5672}",
            "InputQueue": "${WORLD_INPUT_QUEUE:-WorldServer_1}"
        }
    },
    "Database": {
        "Auth": {
            "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_AUTH_DB:-nexus_forever_auth}",
            "Provider": "MySql"
        },
        "Character": {
            "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_CHARACTER_DB:-nexus_forever_character}",
            "Provider": "MySql"
        },
        "World": {
            "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_WORLD_DB:-nexus_forever_world}",
            "Provider": "MySql"
        }
    },
    "GameTable": {
        "GameTablePath": "${GAME_TABLE_PATH:-tbl}",
        "Cache": {
            "UseCache": true,
            "CachePath": "${CACHE_PATH:-cache}"
        }
    },
    "Realm": {
        "Map": {
            "MapPath": "${MAP_PATH:-map}",
            "PrecacheBaseMaps": [22, 51, 1061],
            "PrecacheMapSpawns": [22, 51, 1061],
            "SynchronousUpdate": false,
            "GridActionThreshold": 100,
            "GridActionMaxRetry": 5,
            "GridUnloadTimer": 3600,
            "MaxInstances": ${MAX_INSTANCES:-10}
        },
        "RealmId": ${REALM_ID:-1},
        "MessageOfTheDay": "${MOTD:-Welcome to this NexusForever server!}",
        "LengthOfInGameDay": ${LENGTH_OF_INGAME_DAY:-12600},
        "CrossFactionChat": ${CROSS_FACTION_CHAT:-true},
        "MaxPlayers": ${MAX_PLAYERS:-50}
    },
    "Script": {
        "Enable": ${SCRIPT_ENABLE:-true},
        "Directory": "",
        "Dynamic": {
            "Enable": true,
            "Directory": ""
        }
    }
}
EOF

echo "WorldServer.json generated:"
cat /app/WorldServer.json

# Create cache directory
mkdir -p /app/cache

exec dotnet NexusForever.WorldServer.dll
