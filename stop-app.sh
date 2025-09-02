        #!/usr/bin/env bash
        set -euo pipefail

        DB_NAME_C=${DB_NAME_C:-myapp-db}
        WEB_NAME_C=${WEB_NAME_C:-myapp-web}

        echo "==> Stopping containers (state is preserved)"
        for C in "${WEB_NAME_C}" "${DB_NAME_C}"; do
          if docker ps --format '{{.Names}}' | grep -qx "$C"; then
            docker stop "$C" >/dev/null && echo "Stopped $C"
          else
            echo "$C not running (ok)"
          fi
        done
        echo "Stopping app ..."
    