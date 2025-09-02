        #!/usr/bin/env bash
        set -euo pipefail

        APP_IMAGE=${APP_IMAGE:-myapp-web:1.0.0}
        APP_NETWORK=${APP_NETWORK:-myapp-net}
        DB_VOLUME=${DB_VOLUME:-myapp-pgdata}
        DB_NAME_C=${DB_NAME_C:-myapp-db}
        WEB_NAME_C=${WEB_NAME_C:-myapp-web}

        echo "==> Stopping containers if running"
        for C in "${WEB_NAME_C}" "${DB_NAME_C}"; do
          if docker ps --format '{{.Names}}' | grep -qx "$C"; then
            docker stop "$C" >/dev/null || true
          fi
        done

        echo "==> Removing containers"
        for C in "${WEB_NAME_C}" "${DB_NAME_C}"; do
          if docker ps -a --format '{{.Names}}' | grep -qx "$C"; then
            docker rm -f "$C" >/dev/null || true
            echo "Removed $C"
          fi
        done

        echo "==> Removing network ${APP_NETWORK} (if exists)"
        docker network rm "${APP_NETWORK}" >/dev/null 2>&1 || true

        echo "==> Removing volume ${DB_VOLUME} (this DELETES DB DATA)"
        docker volume rm "${DB_VOLUME}" >/dev/null 2>&1 || true

        echo "==> Removing app image ${APP_IMAGE}"
        docker rmi "${APP_IMAGE}" >/dev/null 2>&1 || true

        echo "Removed app."
    