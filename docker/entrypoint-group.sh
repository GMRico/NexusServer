#!/bin/bash
set -e

# Generate GroupServer.json from environment variables
cat > /app/GroupServer.json <<EOF
{
    "Network": {
        "Internal": {
            "Broker": "${BROKER_TYPE:-RabbitMQ}",
            "ConnectionString": "${RABBITMQ_CONNECTION_STRING:-amqp://guest:guest@rabbitmq:5672}",
            "InputQueue": "${GROUP_INPUT_QUEUE:-GroupServer}"
        }
    },
    "Database": {
        "Group": {
            "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_GROUP_DB:-nexus_forever_group}",
            "Provider": "MySql"
        }
    },
    "API": {
        "Character": {
            "Host": "http://${CHARACTER_API_HOST:-character-api}:${CHARACTER_API_PORT:-4000}"
        }
    }
}
EOF

echo "GroupServer.json generated:"
cat /app/GroupServer.json

exec dotnet NexusForever.Server.GroupServer.dll
