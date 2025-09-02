    # CCS3308 — Dockerized Web App (Flask + PostgreSQL)

    A simple two-service application to satisfy the assignment requirements:
    - **Service 1:** Flask web app (`myapp-web`) listening on port **5000**.
    - **Service 2:** PostgreSQL database (`myapp-db`) listening on port **5432**.
    - **Persistent state:** Database files are stored in a **named volume** `myapp-pgdata` so data survives container restarts and `stop-app.sh`.

    ## Deployment Requirements
    - Ubuntu 22.04+ (or similar)
    - Docker Engine 24+
    - (Optional) Docker Compose v2 plugin

    ## Application Description
    A minimal message board. You can post short messages; they are saved in PostgreSQL and displayed on the home page.

    ## Network and Volume Details
    - **Network:** `myapp-net` (bridge) for container-to-container communication.
    - **Volume:** `myapp-pgdata` mounted at `/var/lib/postgresql/data` to persist DB state.

    ## Container Configuration
    - **DB env:** `POSTGRES_DB=appdb`, `POSTGRES_USER=appuser`, `POSTGRES_PASSWORD=apppass`.
    - **Web env:** `DB_HOST=myapp-db`, `DB_NAME=appdb`, `DB_USER=appuser`, `DB_PASSWORD=apppass`.
    - **Restart policy:** `unless-stopped` on both containers.
    - **Healthcheck (DB):** `pg_isready` to gate app startup.

    ## Container List
    - `myapp-db`: PostgreSQL 16, exposes `5432`, uses volume `myapp-pgdata`.
    - `myapp-web`: Flask app on port `5000`.

    ## Instructions (Plain Docker scripts)
    ```bash
    # 1) One-time: prepare images, network, and volume
    ./prepare-app.sh

    # 2) Run the stack (DB + Web)
    ./start-app.sh
    # The app will be available at: http://localhost:5000

    # 3) Pause the application without losing data
    ./stop-app.sh

    # 4) Remove everything created in prepare (containers, network, volume, image)
    ./remove-app.sh
    ```

    ## Optional: Using Docker Compose
    ```bash
    docker compose up -d --build
    # Open http://localhost:5000
    docker compose down           # stops containers, keeps volume by default
    docker compose down -v        # stops containers and removes the volume (data loss)
    ```

    ## File Structure
    ```text
    .
    ├── app
    │   ├── app.py
    │   ├── Dockerfile
    │   └── requirements.txt
    ├── docker-compose.yaml
    ├── prepare-app.sh
    ├── start-app.sh
    ├── stop-app.sh
    └── remove-app.sh
    ```

    ## Notes
    - You can override defaults via env vars (e.g., `APP_PORT=8080 ./start-app.sh`).
    - The `remove-app.sh` script deletes the named volume which permanently erases DB data.
    