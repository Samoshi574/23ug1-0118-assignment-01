        #!/usr/bin/env bash
        set -euo pipefail

        APP_IMAGE=${APP_IMAGE:-myapp-web:1.0.0}
        DB_IMAGE=${DB_IMAGE:-postgres:16-alpine}

        APP_NETWORK=${APP_NETWORK:-myapp-net}
        DB_VOLUME=${DB_VOLUME:-myapp-pgdata}

        # Container names
        DB_NAME_C=${DB_NAME_C:-myapp-db}
        WEB_NAME_C=${WEB_NAME_C:-myapp-web}

        # App port
        APP_PORT=${APP_PORT:-5000}

        # DB settings
        POSTGRES_DB=${POSTGRES_DB:-appdb}
        POSTGRES_USER=${POSTGRES_USER:-appuser}
        POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-apppass}

        echo "==> Ensuring network and volume exist"
        docker network inspect "${APP_NETWORK}" >/dev/null 2>&1 || docker network create "${APP_NETWORK}"
        docker volume inspect "${DB_VOLUME}" >/dev/null 2>&1 || docker volume create "${DB_VOLUME}" >/dev/null

        # Start DB container (or restart if exists but stopped)
        if docker ps -a --format '{{.Names}}' | grep -qx "${DB_NAME_C}"; then
          if ! docker ps --format '{{.Names}}' | grep -qx "${DB_NAME_C}"; then
            echo "==> Starting existing DB container ${DB_NAME_C}"
            docker start "${DB_NAME_C}" >/dev/null
          else
            echo "==> DB container ${DB_NAME_C} is already running"
          fi
        else
          echo "==> Running DB container ${DB_NAME_C}"
          docker run -d --name "${DB_NAME_C}"             --network "${APP_NETWORK}"             -p 5432:5432             -e POSTGRES_DB="${POSTGRES_DB}"             -e POSTGRES_USER="${POSTGRES_USER}"             -e POSTGRES_PASSWORD="${POSTGRES_PASSWORD}"             --health-cmd='pg_isready -U $$POSTGRES_USER -d $$POSTGRES_DB || exit 1'             --health-interval=5s --health-retries=10 --health-timeout=3s             --restart unless-stopped             -v "${DB_VOLUME}:/var/lib/postgresql/data"             "${DB_IMAGE}" >/dev/null
        fi

        echo "==> Waiting for database to become healthy..."
        for i in {1..60}; do
          STATUS=$(docker inspect --format='{{json .State.Health.Status}}' "${DB_NAME_C}" 2>/dev/null || echo '"starting"')
          if [[ "${STATUS}" == ""healthy"" ]]; then
            echo "Database is healthy."
            break
          fi
          sleep 2
          if [[ $i -eq 60 ]]; then
            echo "ERROR: Database did not become healthy in time."
            docker logs "${DB_NAME_C}" || true
            exit 1
          fi
        done

        # Start app container (or restart if exists but stopped)
        if docker ps -a --format '{{.Names}}' | grep -qx "${WEB_NAME_C}"; then
          if ! docker ps --format '{{.Names}}' | grep -qx "${WEB_NAME_C}"; then
            echo "==> Starting existing web container ${WEB_NAME_C}"
            docker start "${WEB_NAME_C}" >/dev/null
          else
            echo "==> Web container ${WEB_NAME_C} is already running"
          fi
        else
          echo "==> Running web container ${WEB_NAME_C}"
          docker run -d --name "${WEB_NAME_C}"             --network "${APP_NETWORK}"             -p "${APP_PORT}:5000"             -e DB_HOST="${DB_NAME_C}"             -e DB_NAME="${POSTGRES_DB}"             -e DB_USER="${POSTGRES_USER}"             -e DB_PASSWORD="${POSTGRES_PASSWORD}"             --restart unless-stopped             "${APP_IMAGE}" >/dev/null
        fi

        echo "Running app ..."
        echo "The app is available at http://localhost:${APP_PORT}"
    