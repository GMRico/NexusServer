#!/bin/bash
set -e

MYSQL_HOST="${MYSQL_HOST:-mysql}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-nexusforever}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-nexusforever}"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-root}"

MYSQL_AUTH_DB="${MYSQL_AUTH_DB:-nexus_forever_auth}"
MYSQL_CHARACTER_DB="${MYSQL_CHARACTER_DB:-nexus_forever_character}"
MYSQL_WORLD_DB="${MYSQL_WORLD_DB:-nexus_forever_world}"
MYSQL_GROUP_DB="${MYSQL_GROUP_DB:-nexus_forever_group}"
MYSQL_CHAT_DB="${MYSQL_CHAT_DB:-nexus_forever_chat}"

ACCOUNT_USERNAME="${ACCOUNT_USERNAME:-nexusforever}"
ACCOUNT_PASSWORD="${ACCOUNT_PASSWORD:-nexusforever}"

WORLD_DATABASE_PATH="${WORLD_DATABASE_PATH:-}"

# Public host advertised to clients in the realm list. Must be reachable
# from any machine the WildStar client runs on (e.g. your LAN IP).
SERVER_PUBLIC_HOST="${SERVER_PUBLIC_HOST:-}"
SERVER_PUBLIC_PORT="${SERVER_PUBLIC_PORT:-24000}"

echo "=== NexusForever Database Migration ==="
echo "Waiting for MySQL at ${MYSQL_HOST}:${MYSQL_PORT}..."

# Wait for MySQL to be ready
until mysqladmin ping -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u root -p"$MYSQL_ROOT_PASSWORD" --silent 2>/dev/null; do
    echo "MySQL not ready yet, waiting..."
    sleep 2
done

echo "MySQL is ready!"

# Create databases if they don't exist
echo "Ensuring databases exist..."
mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u root -p"$MYSQL_ROOT_PASSWORD" <<SQL
CREATE DATABASE IF NOT EXISTS \`${MYSQL_AUTH_DB}\`;
CREATE DATABASE IF NOT EXISTS \`${MYSQL_CHARACTER_DB}\`;
CREATE DATABASE IF NOT EXISTS \`${MYSQL_WORLD_DB}\`;
CREATE DATABASE IF NOT EXISTS \`${MYSQL_GROUP_DB}\`;
CREATE DATABASE IF NOT EXISTS \`${MYSQL_CHAT_DB}\`;

CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_AUTH_DB}\`.* TO '${MYSQL_USER}'@'%';
GRANT ALL PRIVILEGES ON \`${MYSQL_CHARACTER_DB}\`.* TO '${MYSQL_USER}'@'%';
GRANT ALL PRIVILEGES ON \`${MYSQL_WORLD_DB}\`.* TO '${MYSQL_USER}'@'%';
GRANT ALL PRIVILEGES ON \`${MYSQL_GROUP_DB}\`.* TO '${MYSQL_USER}'@'%';
GRANT ALL PRIVILEGES ON \`${MYSQL_CHAT_DB}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
SQL

echo "Databases and user created."

# Generate AspireMigrations.json
cat > /app/AspireMigrations.json <<EOF
{
    "AccountCreation": {
        "Username": "${ACCOUNT_USERNAME}",
        "Password": "${ACCOUNT_PASSWORD}"
    },
    "WorldDatabase": {
        "Path": "${WORLD_DATABASE_PATH}"
    },
    "ConnectionStrings": {
        "authdb": "server=${MYSQL_HOST};port=${MYSQL_PORT};user=${MYSQL_USER};password=${MYSQL_PASSWORD};database=${MYSQL_AUTH_DB}",
        "characterdb": "server=${MYSQL_HOST};port=${MYSQL_PORT};user=${MYSQL_USER};password=${MYSQL_PASSWORD};database=${MYSQL_CHARACTER_DB}",
        "worlddb": "server=${MYSQL_HOST};port=${MYSQL_PORT};user=${MYSQL_USER};password=${MYSQL_PASSWORD};database=${MYSQL_WORLD_DB}",
        "groupdb": "server=${MYSQL_HOST};port=${MYSQL_PORT};user=${MYSQL_USER};password=${MYSQL_PASSWORD};database=${MYSQL_GROUP_DB}",
        "chatdb": "server=${MYSQL_HOST};port=${MYSQL_PORT};user=${MYSQL_USER};password=${MYSQL_PASSWORD};database=${MYSQL_CHAT_DB}"
    }
}
EOF

echo "AspireMigrations.json generated:"
cat /app/AspireMigrations.json

# Clone world database if path is set and directory doesn't exist yet
if [ -n "$WORLD_DATABASE_PATH" ] && [ ! -d "$WORLD_DATABASE_PATH" ]; then
    echo "Cloning NexusForever WorldDatabase..."
    git clone https://github.com/NexusForever/NexusForever.WorldDatabase.git "$WORLD_DATABASE_PATH"
    echo "WorldDatabase cloned to $WORLD_DATABASE_PATH"
fi

echo "Running EF Core migrations and account creation..."
dotnet NexusForever.Aspire.Database.Migrations.dll

# Update the realm host advertised to clients. The EF migration seeds
# `server` with host=127.0.0.1, which only works when the client runs on
# the same machine as the server. For a LAN or remote setup the Windows
# client must be told to connect to the server's actual IP.
if [ -n "$SERVER_PUBLIC_HOST" ]; then
    echo "Setting realm host to ${SERVER_PUBLIC_HOST}:${SERVER_PUBLIC_PORT} in ${MYSQL_AUTH_DB}.server..."
    mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u root -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_AUTH_DB" <<SQL
UPDATE server SET host = '${SERVER_PUBLIC_HOST}', port = ${SERVER_PUBLIC_PORT} WHERE id = 1;
SQL
    echo "Realm host updated."
else
    echo "SERVER_PUBLIC_HOST not set — realm host left at migration default (127.0.0.1)."
    echo "Clients on other machines will NOT be able to connect. Set SERVER_PUBLIC_HOST to your LAN IP."
fi
