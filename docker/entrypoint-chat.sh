#!/bin/bash
set -e

# Generate ChatServer.json from environment variables
cat > /app/ChatServer.json <<EOF
{
    "Network": {
        "Internal": {
            "Broker": "${BROKER_TYPE:-RabbitMQ}",
            "ConnectionString": "${RABBITMQ_CONNECTION_STRING:-amqp://guest:guest@rabbitmq:5672}",
            "InputQueue": "${CHAT_INPUT_QUEUE:-ChatServer}"
        }
    },
    "Database": {
        "Chat": {
            "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_CHAT_DB:-nexus_forever_chat}",
            "Provider": "MySql"
        }
    },
    "API": {
        "Character": {
            "Host": "http://${CHARACTER_API_HOST:-character-api}:${CHARACTER_API_PORT:-4000}"
        }
    },
    "GameTable": {
        "GameTablePath": "${GAME_TABLE_PATH:-tbl}",
        "Cache": {
            "UseCache": true,
            "CachePath": "${CACHE_PATH:-cache}"
        }
    }
}
EOF

echo "ChatServer.json generated:"
cat /app/ChatServer.json

mkdir -p /app/cache

exec dotnet NexusForever.Server.ChatServer.dll
