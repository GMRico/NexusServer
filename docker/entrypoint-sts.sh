#!/bin/bash
set -e

# Generate StsServer.json from environment variables
cat > /app/StsServer.json <<EOF
{
    "Network": {
        "Host": "0.0.0.0",
        "Port": ${STS_PORT:-6600}
    },
    "Database": {
        "Auth": {
            "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_AUTH_DB:-nexus_forever_auth}",
            "Provider": "MySql"
        }
    }
}
EOF

echo "StsServer.json generated:"
cat /app/StsServer.json

exec dotnet NexusForever.StsServer.dll
