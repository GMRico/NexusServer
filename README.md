## NexusForever
[![Discord](https://img.shields.io/discord/499473932131500034.svg?style=flat&logo=discord)](https://discord.gg/8wT3GEQ)

### Information
A server emulator for WildStar written in C# that supports build 16042.

### Getting Started
[Server Setup Guide](https://www.emulator.ws/installation/server-guide)

### Requirements
 * Visual Studio 2026 (.NET 10 and C# 14 support required)
 * MySQL Server (or equivalent, eg: MariaDB)
 * Message Broker (RabbitMQ or Azure Service Bus)
 * WildStar 16042 client

### Docker Setup (Recommended)
Run the entire server stack in Docker with no local dependencies beyond Docker itself.

#### Requirements
 * [Docker](https://docs.docker.com/get-docker/) with Compose v2
 * **WildStar 16042 client** — the server needs game table (`.tbl`) and base map (`.nfmap`) files extracted from the client. These files are not included and cannot be distributed. You must own the client.

#### 1. Extract Game Data
The server reads game tables and map data that only exist inside the WildStar client's `Patch` directory. A helper script runs the extraction inside Docker so nothing needs to be installed on your machine:
```bash
./docker/extract-gamedata.sh /path/to/WildStar/Patch
```
This produces `gamedata/tbl/` and `gamedata/map/` directories. You only need to do this once.

> **Where is the Patch folder?**
> * Windows: `C:\Program Files (x86)\NCSOFT\WildStar\Patch`
> * Wine/Lutris: `~/.wine/drive_c/Program Files (x86)/NCSOFT/WildStar/Patch`

#### 2. Configure (Optional)
Copy the example environment file and edit as needed:
```bash
cp .env.example .env
```
All settings have sensible defaults. Key options:

| Variable | Default | Description |
|----------|---------|-------------|
| `ACCOUNT_USERNAME` | `nexusforever` | Default login account created on first run |
| `ACCOUNT_PASSWORD` | `nexusforever` | Password for the default account |
| `SERVER_PUBLIC_HOST` | _(empty → 127.0.0.1)_ | **Required for LAN/remote play.** Host the client is told to connect to after auth. Set to your LAN IP (e.g. `192.168.1.50`) if the game runs on a different machine. |
| `MOTD` | `Welcome to this NexusForever server!` | Message of the day shown to players |
| `MAX_PLAYERS` | `50` | Maximum concurrent players |
| `TBL_PATH` | `./gamedata/tbl` | Host path to extracted game tables |
| `MAP_PATH` | `./gamedata/map` | Host path to extracted base maps |

> **Playing from a different machine?** You _must_ set `SERVER_PUBLIC_HOST` before first run, otherwise the auth server will hand the client `127.0.0.1` as the realm address and the client will try to connect to itself. If you already ran `make up` with the default, update the value and run `make migrate` to rewrite the realm row.

#### 3. Start the Server
```bash
# Build and start everything
make up

# Or without make:
docker compose up -d
```
On first run this will:
 1. Build all server images from source (.NET 10)
 2. Start MySQL and RabbitMQ
 3. Run EF Core database migrations (creates all 5 databases)
 4. Create the default login account
 5. Clone and import the [World Database](https://github.com/NexusForever/NexusForever.WorldDatabase) SQL files
 6. Start all server components

#### 4. Verify
```bash
make status
```
You should see `healthy` for all services (except `world-server` and `chat-server` if game data is missing).

#### Architecture
The stack runs 9 containers:

| Container | Port | Role |
|-----------|------|------|
| `mysql` | 3306 | Database (5 schemas) |
| `rabbitmq` | 5672, 15672 | Message broker + management UI |
| `db-migrations` | — | Runs once: migrations, account creation, world DB import |
| `auth-server` | 23115 | Account authentication |
| `sts-server` | 6600 | Security token service |
| `character-api` | 4000 | Character REST API |
| `world-server` | 24000, 5000 | Main game server + web console |
| `chat-server` | — | Chat (via RabbitMQ) |
| `group-server` | — | Groups and guilds (via RabbitMQ) |

#### Makefile Commands
```
make help             Show all commands
make up               Start the full stack
make down             Stop everything (preserves data)
make status           Service status with health summary
make logs s=<svc>     Tail logs for a service
make logs-f s=<svc>   Follow logs live
make restart s=<svc>  Restart a specific service
make rebuild s=<svc>  Rebuild a single image from scratch
make shell s=<svc>    Bash into a running container
make db-shell         Open a MySQL shell
make migrate          Re-run database migrations
make extract client=  Extract game data from WildStar client
make clean            Remove containers, keep data
make nuke             Full reset (deletes all data)
```

#### Connecting a Client
Copy `NexusForever.ClientConnector.exe` and `Newtonsoft.Json.dll` from the build output into your WildStar `Client64` folder. Run the connector as administrator and enter your server's IP (`127.0.0.1` for local).

---

### Branches
NexusForever has multiple branches:
* **[Master](https://github.com/NexusForever/NexusForever/tree/master)**  
Latest stable release, develop is merged into master once enough content has accumulated in develop.  
Compiled binary releases are based on this branch.
* **[Game Rework](https://github.com/NexusForever/NexusForever/tree/game_rework)**  
Current active development branch, major refactors and updates to the project are underway in this branch.  
All PR's should be targeted to this branch.  
This branch will eventually be merged back into develop.  
* **[Develop](https://github.com/NexusForever/NexusForever/tree/develop)**  
~~Active development branch with the latest features but may be unstable.  
Any new pull requests must be targed towards this branch.~~

### Links
 * [Website](https://emulator.ws)
 * [Discord](https://discord.gg/8wT3GEQ)
 * [World Database](https://github.com/NexusForever/NexusForever.WorldDatabase)

## Build Status
### Windows
Automated builds that will run on Windows or Windows Server.

Master:  
![Master](https://dev.azure.com/NexusForever/NexusForever/_apis/build/status/NexusForever%20Master%20Windows)  
Game Rework:  
![Game Rework](https://dev.azure.com/NexusForever/NexusForever/_apis/build/status/NexusForever%20Develop%20Windows?branchName=game_rework)  
Development:  
![Development](https://dev.azure.com/NexusForever/NexusForever/_apis/build/status/NexusForever%20Develop%20Windows?branchName=develop)
### Linux
Automated builds that will run on various Linux distributions.  
See the [.NET runtime identifer documentation](https://docs.microsoft.com/en-us/dotnet/core/rid-catalog#linux-rids)  for more information on exact distributions.

Master:  
![Master](https://dev.azure.com/NexusForever/NexusForever/_apis/build/status/NexusForever%20Master%20Linux)  
Game Rework:  
![Game Rework](https://dev.azure.com/NexusForever/NexusForever/_apis/build/status/NexusForever%20Develop%20Linux?branchName=game_rework)  
Development:  
![Development](https://dev.azure.com/NexusForever/NexusForever/_apis/build/status/NexusForever%20Develop%20Linux?branchName=develop)
