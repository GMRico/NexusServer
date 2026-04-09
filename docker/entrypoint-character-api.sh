#!/bin/bash
set -e

# Generate CharacterAPI.json from environment variables
cat > /app/CharacterAPI.json <<EOF
{
    "urls": "http://0.0.0.0:${CHARACTER_API_PORT:-4000}",
    "Database": {
        "Auth": {
            "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_AUTH_DB:-nexus_forever_auth}",
            "Provider": "MySql"
        },
        "Character": [
            {
                "RealmId": ${REALM_ID:-1},
                "ConnectionString": "server=${MYSQL_HOST:-mysql};port=${MYSQL_PORT:-3306};user=${MYSQL_USER:-nexusforever};password=${MYSQL_PASSWORD:-nexusforever};database=${MYSQL_CHARACTER_DB:-nexus_forever_character}",
                "Provider": "MySql"
            }
        ]
    }
}
EOF

echo "CharacterAPI.json generated:"
cat /app/CharacterAPI.json

exec dotnet NexusForever.API.Character.dll
