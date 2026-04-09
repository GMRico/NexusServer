#!/bin/bash
set -e

# Generate AuthServer.json from environment variables
cat > /app/AuthServer.json <<EOF
{
    "Network": {
        "Host": "0.0.0.0",
        "Port": ${AUTH_PORT:-23115}
    },
    "Database": {
        "Auth": {
            "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_AUTH_DB:-nexus_forever_auth}",
            "Provider": "MySql"
        }
    }
}
EOF

echo "AuthServer.json generated:"
cat /app/AuthServer.json

exec dotnet NexusForever.AuthServer.dll
