# =============================================================================
# NexusForever Multi-stage Dockerfile
# Builds all server components from source and produces runtime images
# =============================================================================

# -----------------------------------------------------------------------------
# Stage 1: Build all projects
# -----------------------------------------------------------------------------
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src

# Copy central package management
COPY Source/Directory.Packages.props Source/Directory.Packages.props

# Copy all csproj files for restore layer caching
# (Excluding Aspire.AppHost which requires the Aspire SDK not available in standard images)
COPY Source/NexusForever.API/NexusForever.API.csproj Source/NexusForever.API/
COPY Source/NexusForever.API.Character/NexusForever.API.Character.csproj Source/NexusForever.API.Character/
COPY Source/NexusForever.API.Character.Client/NexusForever.API.Character.Client.csproj Source/NexusForever.API.Character.Client/
COPY Source/NexusForever.Aspire.Database.Migrations/NexusForever.Aspire.Database.Migrations.csproj Source/NexusForever.Aspire.Database.Migrations/
COPY Source/NexusForever.AuthServer/NexusForever.AuthServer.csproj Source/NexusForever.AuthServer/
COPY Source/NexusForever.Cryptography/NexusForever.Cryptography.csproj Source/NexusForever.Cryptography/
COPY Source/NexusForever.Database/NexusForever.Database.csproj Source/NexusForever.Database/
COPY Source/NexusForever.Database.Auth/NexusForever.Database.Auth.csproj Source/NexusForever.Database.Auth/
COPY Source/NexusForever.Database.Character/NexusForever.Database.Character.csproj Source/NexusForever.Database.Character/
COPY Source/NexusForever.Database.Chat/NexusForever.Database.Chat.csproj Source/NexusForever.Database.Chat/
COPY Source/NexusForever.Database.Group/NexusForever.Database.Group.csproj Source/NexusForever.Database.Group/
COPY Source/NexusForever.Database.World/NexusForever.Database.World.csproj Source/NexusForever.Database.World/
COPY Source/NexusForever.Game/NexusForever.Game.csproj Source/NexusForever.Game/
COPY Source/NexusForever.Game.Abstract/NexusForever.Game.Abstract.csproj Source/NexusForever.Game.Abstract/
COPY Source/NexusForever.Game.Static/NexusForever.Game.Static.csproj Source/NexusForever.Game.Static/
COPY Source/NexusForever.GameTable/NexusForever.GameTable.csproj Source/NexusForever.GameTable/
COPY Source/NexusForever.IO/NexusForever.IO.csproj Source/NexusForever.IO/
COPY Source/NexusForever.MapGenerator/NexusForever.MapGenerator.csproj Source/NexusForever.MapGenerator/
COPY Source/NexusForever.Network/NexusForever.Network.csproj Source/NexusForever.Network/
COPY Source/NexusForever.Network.Auth/NexusForever.Network.Auth.csproj Source/NexusForever.Network.Auth/
COPY Source/NexusForever.Network.Internal/NexusForever.Network.Internal.csproj Source/NexusForever.Network.Internal/
COPY Source/NexusForever.Network.Sts/NexusForever.Network.Sts.csproj Source/NexusForever.Network.Sts/
COPY Source/NexusForever.Network.World/NexusForever.Network.World.csproj Source/NexusForever.Network.World/
COPY Source/NexusForever.Script/NexusForever.Script.csproj Source/NexusForever.Script/
COPY Source/NexusForever.Script.Alizar/NexusForever.Script.Alizar.csproj Source/NexusForever.Script.Alizar/
COPY Source/NexusForever.Script.Arcterra/NexusForever.Script.Arcterra.csproj Source/NexusForever.Script.Arcterra/
COPY Source/NexusForever.Script.Farside/NexusForever.Script.Farside.csproj Source/NexusForever.Script.Farside/
COPY Source/NexusForever.Script.Instance/NexusForever.Script.Instance.csproj Source/NexusForever.Script.Instance/
COPY Source/NexusForever.Script.Isigrol/NexusForever.Script.Isigrol.csproj Source/NexusForever.Script.Isigrol/
COPY Source/NexusForever.Script.Main/NexusForever.Script.Main.csproj Source/NexusForever.Script.Main/
COPY Source/NexusForever.Script.Olyssia/NexusForever.Script.Olyssia.csproj Source/NexusForever.Script.Olyssia/
COPY Source/NexusForever.Server.ChatServer/NexusForever.Server.ChatServer.csproj Source/NexusForever.Server.ChatServer/
COPY Source/NexusForever.Server.GroupServer/NexusForever.Server.GroupServer.csproj Source/NexusForever.Server.GroupServer/
COPY Source/NexusForever.Shared/NexusForever.Shared.csproj Source/NexusForever.Shared/
COPY Source/NexusForever.StsServer/NexusForever.StsServer.csproj Source/NexusForever.StsServer/
COPY Source/NexusForever.WorldServer/NexusForever.WorldServer.csproj Source/NexusForever.WorldServer/

# Restore each publishable project individually (avoids needing Aspire SDK)
RUN dotnet restore Source/NexusForever.WorldServer/NexusForever.WorldServer.csproj \
 && dotnet restore Source/NexusForever.AuthServer/NexusForever.AuthServer.csproj \
 && dotnet restore Source/NexusForever.StsServer/NexusForever.StsServer.csproj \
 && dotnet restore Source/NexusForever.Server.ChatServer/NexusForever.Server.ChatServer.csproj \
 && dotnet restore Source/NexusForever.Server.GroupServer/NexusForever.Server.GroupServer.csproj \
 && dotnet restore Source/NexusForever.API.Character/NexusForever.API.Character.csproj \
 && dotnet restore Source/NexusForever.Aspire.Database.Migrations/NexusForever.Aspire.Database.Migrations.csproj \
 && dotnet restore Source/NexusForever.MapGenerator/NexusForever.MapGenerator.csproj

# Copy all source code
COPY Source/ Source/

# Publish each server project
RUN dotnet publish Source/NexusForever.WorldServer/NexusForever.WorldServer.csproj \
    -c Release -o /app/world-server --no-restore

RUN dotnet publish Source/NexusForever.AuthServer/NexusForever.AuthServer.csproj \
    -c Release -o /app/auth-server --no-restore

RUN dotnet publish Source/NexusForever.StsServer/NexusForever.StsServer.csproj \
    -c Release -o /app/sts-server --no-restore

RUN dotnet publish Source/NexusForever.Server.ChatServer/NexusForever.Server.ChatServer.csproj \
    -c Release -o /app/chat-server --no-restore

RUN dotnet publish Source/NexusForever.Server.GroupServer/NexusForever.Server.GroupServer.csproj \
    -c Release -o /app/group-server --no-restore

RUN dotnet publish Source/NexusForever.API.Character/NexusForever.API.Character.csproj \
    -c Release -o /app/character-api --no-restore

RUN dotnet publish Source/NexusForever.Aspire.Database.Migrations/NexusForever.Aspire.Database.Migrations.csproj \
    -c Release -o /app/db-migrations --no-restore

RUN dotnet publish Source/NexusForever.MapGenerator/NexusForever.MapGenerator.csproj \
    -c Release -o /app/map-generator --no-restore

# -----------------------------------------------------------------------------
# Stage 2: Runtime base image (shared)
# -----------------------------------------------------------------------------
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime-base

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    jq \
    git \
    default-mysql-client \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# World Server
# -----------------------------------------------------------------------------
FROM runtime-base AS world-server

WORKDIR /app
COPY --from=build /app/world-server .
COPY docker/entrypoint-world.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Game data volumes: tbl/ and map/ must be mounted
VOLUME ["/app/tbl", "/app/map"]

EXPOSE 24000 5000

ENTRYPOINT ["/entrypoint.sh"]

# -----------------------------------------------------------------------------
# Auth Server
# -----------------------------------------------------------------------------
FROM runtime-base AS auth-server

WORKDIR /app
COPY --from=build /app/auth-server .
COPY docker/entrypoint-auth.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 23115

ENTRYPOINT ["/entrypoint.sh"]

# -----------------------------------------------------------------------------
# STS Server
# -----------------------------------------------------------------------------
FROM runtime-base AS sts-server

WORKDIR /app
COPY --from=build /app/sts-server .
COPY docker/entrypoint-sts.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 6600

ENTRYPOINT ["/entrypoint.sh"]

# -----------------------------------------------------------------------------
# Chat Server
# -----------------------------------------------------------------------------
FROM runtime-base AS chat-server

WORKDIR /app
COPY --from=build /app/chat-server .
COPY docker/entrypoint-chat.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

# -----------------------------------------------------------------------------
# Group Server
# -----------------------------------------------------------------------------
FROM runtime-base AS group-server

WORKDIR /app
COPY --from=build /app/group-server .
COPY docker/entrypoint-group.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

# -----------------------------------------------------------------------------
# Character API
# -----------------------------------------------------------------------------
FROM runtime-base AS character-api

WORKDIR /app
COPY --from=build /app/character-api .
COPY docker/entrypoint-character-api.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 4000

ENTRYPOINT ["/entrypoint.sh"]

# -----------------------------------------------------------------------------
# Database Migrations
# -----------------------------------------------------------------------------
FROM runtime-base AS db-migrations

WORKDIR /app
COPY --from=build /app/db-migrations .
COPY docker/entrypoint-db-migrations.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

# -----------------------------------------------------------------------------
# Map Generator (utility image for extracting game data)
# -----------------------------------------------------------------------------
FROM runtime-base AS map-generator

WORKDIR /app
COPY --from=build /app/map-generator .

ENTRYPOINT ["dotnet", "NexusForever.MapGenerator.dll"]
