        #!/usr/bin/env bash
        set -euo pipefail

        APP_IMAGE=${APP_IMAGE:-myapp-web:1.0.0}
        APP_DIR=${APP_DIR:-"./app"}
        DB_IMAGE=${DB_IMAGE:-postgres:16-alpine}
        APP_NETWORK=${APP_NETWORK:-myapp-net}
        DB_VOLUME=${DB_VOLUME:-myapp-pgdata}

        echo "==> Pulling database image ${DB_IMAGE} (if missing)"
        docker image inspect "${DB_IMAGE}" >/dev/null 2>&1 || docker pull "${DB_IMAGE}"

        echo "==> Building application image ${APP_IMAGE} from ${APP_DIR}"
        docker build -t "${APP_IMAGE}" "${APP_DIR}"

        echo "==> Creating network ${APP_NETWORK} (if not exists)"
        docker network inspect "${APP_NETWORK}" >/dev/null 2>&1 || docker network create "${APP_NETWORK}"

        echo "==> Creating named volume ${DB_VOLUME} (if not exists)"
        docker volume inspect "${DB_VOLUME}" >/dev/null 2>&1 || docker volume create "${DB_VOLUME}" >/dev/null

        echo "Prepared app."
    