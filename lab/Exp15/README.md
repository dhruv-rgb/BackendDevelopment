# Experiment 15: Django task manager in Docker

A server-rendered Django MVT task manager with create, view, complete/reopen, and delete operations. SQLite stores its database under `docker-data/`; the Docker bind mount keeps that directory on the host so tasks survive container removal.

## Run locally

From this folder, install `pip install -r requirements.txt`, then run `python manage.py migrate` and `python manage.py runserver`. Open `http://127.0.0.1:8000/`. All state-changing forms use POST and include CSRF tokens.

## Build and run with Docker (PowerShell)

```powershell
New-Item -ItemType Directory -Force docker-data | Out-Null
docker build -t dhruv-todo:v1 .
docker images
docker run -d --name todo-app -p 8080:8000 -v "${PWD}/docker-data:/app/docker-data" dhruv-todo:v1
docker ps
docker logs todo-app
```

Open `http://localhost:8080/`. Create a task, then confirm `docker-data/db.sqlite3` exists on the host.

## Prove data persists after container removal

```powershell
docker stop todo-app
docker rm todo-app
docker run -d --name todo-app -p 8080:8000 -v "${PWD}/docker-data:/app/docker-data" dhruv-todo:v1
```

Refresh the page: the task should still be listed because the replacement container uses the same host directory. Inspect logs with `docker logs todo-app`, open a shell with `docker exec -it todo-app sh`, and clean up the container with `docker stop todo-app; docker rm todo-app`.

## Storage mapping

The application reads `DATA_DIR` (default `/app/docker-data` in the image) and stores `db.sqlite3` there. Docker maps the project’s `docker-data/` folder to that path. Removing a container removes its writable layer, but not the host folder. Keep the data folder outside the image; `.dockerignore` excludes the database file from build context.

The image uses Django’s development server for this classroom task. Do not use this configuration as a production deployment.
