# Kiroku Infrastructure

Docker Compose configuration for the [Kiroku](https://github.com/KruzNicolas/Kiroku) ecosystem.

## Overview

This repo orchestrates two services:
- **Kiroku API**: FastAPI backend for video classification and receipt processing.
- **Kiroku Discord Bot**: Bridge bot that routes messages to the API.

Services communicate via Docker's internal network. The API exposes port 8000 for debugging; the bot connects outbound to Discord.

## Quick Start

### Local Development

1. Clone this repo alongside the app repos:
   ```
   ~/Dev/
   ├── Kiroku/
   ├── Kiroku_discord_bot/
   └── kiroku-infra/
   ```

2. Create `.env` from the example:
   ```bash
   cp .env.example .env
   # Edit with your credentials
   ```

3. Start the stack:
   ```bash
   docker compose -f docker-compose.dev.yml up --build
   ```

4. Verify:
   - API: http://localhost:8000/health
   - Logs: `docker compose -f docker-compose.dev.yml logs -f`

### Production (VPS)

1. Install prerequisites:
   ```bash
   curl -fsSL https://get.docker.com | bash
   sudo usermod -aG docker $USER
   # Logout and login again
   ```

2. Login to GHCR (requires a GitHub token with `read:packages`):
   ```bash
   echo YOUR_TOKEN | docker login ghcr.io -u KruzNicolas --password-stdin
   ```

3. Clone and deploy:
   ```bash
   git clone https://github.com/KruzNicolas/kiroku-infra.git
   cd kiroku-infra
   cp .env.example .env
   # Edit .env with production secrets
   ./scripts/deploy.sh
   ```

### Retiring the Japanese study-photo intake

Close the old Discord intake channel without deleting its history. Once the updated images are published, deploy the bot first:

```bash
docker compose config --quiet
docker compose pull bot
docker compose up -d --no-deps bot
docker compose ps bot
```

Verify the bot still routes videos and receipts. Confirm no other clients use `POST /api/v1/study-assets/japanese` before deploying the API:

```bash
docker compose pull api
docker compose up -d --no-deps api
docker compose ps api
```

Once all instances are running the updated builds, remove these obsolete keys from the active environment and the example template. Older bot builds require the Japanese channel ID at startup.

- `DISCORD_CHANNEL_ID_STUDY_JAPANESE`
- `REQUEST_TIMEOUT_STUDY_JAPANESE_SECONDS`
- `NOTION_DATABASE_ID_STUDY_ASSETS_JAPANESE`
- `RATE_LIMIT_STUDY_ASSETS_JP_PER_MIN`

Validate the edited configuration with `docker compose config --quiet`. The existing Notion database and photos are retained, and Japanese video classification is unchanged.

## Files

| File | Purpose |
|------|---------|
| `docker-compose.dev.yml` | Local dev. Builds images from sibling repos. |
| `docker-compose.yml` | Production. Pulls pre-built images from GHCR. |
| `.env.example` | Template for required environment variables. |
| `scripts/deploy.sh` | Pulls latest images and restarts services. |

## Common Commands

```bash
# Start (dev)
docker compose -f docker-compose.dev.yml up -d --build

# View logs
docker compose -f docker-compose.dev.yml logs -f

# Restart a service
docker compose -f docker-compose.dev.yml restart api

# Stop and clean up
docker compose -f docker-compose.dev.yml down
```

## Notes

- The bot uses `API_BASE_URL=http://api:8000` inside Docker (service name resolution).
- Healthchecks ensure the API is ready before the bot starts.
- No reverse proxy needed yet; direct port exposure is sufficient for internal use.
