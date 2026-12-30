# Linux & Docker Automated Healthcheck

A lightweight DevOps demo project that runs an Nginx container via Docker Compose and monitors its availability using both **Docker's native `HEALTHCHECK`** and an external **Bash script scheduled by Cron**.

## Project Structure

    .
    ├── docker-compose.yml       # Nginx service with native HEALTHCHECK
    ├── nginx/
    │   └── default.conf         # Nginx config exposing / and /health endpoints
    ├── scripts/
    │   └── healthcheck.sh       # Bash script checking HTTP status & logging results
    ├── logs/                    # Generated log files (ignored by Git)
    └── .gitignore

## Quick Start

1. Start the Nginx container:

       docker compose up -d

2. Check container health status:

       docker ps

3. Run the healthcheck script manually:

       ./scripts/healthcheck.sh
       cat logs/healthcheck.log

## Sample Log Output

    2026-12-28 19:36:18 +0700 | OK | status=200 | body=healthy | url=http://localhost:8080/health
    2026-12-28 19:39:05 +0700 | FAIL | status=000 | body=<empty> | url=http://localhost:8080/health
    2026-12-28 19:39:20 +0700 | OK | status=200 | body=healthy | url=http://localhost:8080/health

## Cron Automation

Run every 5 minutes via `crontab -e`:

    */5 * * * * /bin/bash -lc 'cd $HOME/projects/linux-docker-healthcheck && ./scripts/healthcheck.sh' >/dev/null 2>&1
