# airflow-lab

Local Apache Airflow lab managed with Docker Compose.

## Discovery Summary

| Item | Status | Evidence |
| --- | --- | --- |
| Main stack | Confirmed | `docker-compose.yaml` uses Apache Airflow, PostgreSQL, Redis and Celery. |
| Local-only scope | Confirmed | Compose comments identify this setup as local development, not production. |
| Airflow API server | Confirmed | `airflow-apiserver` publishes `8080:8080`. |
| Flower UI | Confirmed | `flower` service exists behind the `flower` profile and publishes `5555:5555`. |
| Dockerfile | Not found | No `Dockerfile` is present in the repository root. |
| Python dependency file | Not found | No `requirements.txt`, `pyproject.toml`, `Pipfile` or lockfile was found. |
| Tests | Not found | No test directory or test runner configuration was found. |
| Evals, prompts, notebooks | Not found | No eval, prompt or notebook files were found. |
| AI-first provider usage | Not found | No external AI provider config or API key usage was found. |

## Local Architecture

The local environment starts these Compose services:

| Service | Purpose | Local access |
| --- | --- | --- |
| `airflow-apiserver` | Airflow API and UI entrypoint | http://localhost:8080 |
| `airflow-scheduler` | Schedules DAG runs | Internal only |
| `airflow-dag-processor` | Parses DAG files | Internal only |
| `airflow-worker` | Runs Celery tasks | Internal only |
| `airflow-triggerer` | Runs deferred task triggers | Internal only |
| `airflow-init` | Initializes Airflow metadata and folders | One-shot service |
| `postgres` | Airflow metadata database | Internal only |
| `redis` | Celery broker | Internal only |
| `flower` | Celery monitoring UI, optional profile | http://localhost:5555 when enabled |

Local folders are mounted into the Airflow containers:

```text
dags/    -> /opt/airflow/dags
logs/    -> /opt/airflow/logs
config/  -> /opt/airflow/config
plugins/ -> /opt/airflow/plugins
```

## Prerequisites

- Docker with Docker Compose v2
- Make

On Windows, use a terminal where `make`, Docker and PowerShell are available.

## Configuration

Create your local environment file from the example:

```bash
cp .env.example .env
```

Review `.env` before starting the services. The checked-in `.env.example` contains local development defaults only. Do not commit real secrets in `.env`.

On Linux, set `AIRFLOW_UID` in `.env` to your local user ID. You can find it with:

```bash
id -u
```

## Quick Start

```bash
make setup
make start
```

The first startup runs `airflow-init` through Compose dependencies before the long-running Airflow services are considered ready.

Open http://localhost:8080 and sign in with the local default Airflow user configured in `.env`.

## Without Make

```bash
cp .env.example .env
docker compose up -d
```

To render and validate the Compose configuration:

```bash
docker compose config
```

## Make Commands

```bash
make help                # show available commands
make setup               # copy .env.example to .env only when .env is missing
make build               # build Compose images
make start               # start local services
make stop                # stop local services
make restart             # restart local services
make ps                  # show service status
make logs                # follow logs
make config              # render Compose config
make shell SERVICE=name  # open bash in a running service
```

Example shell access:

```bash
make shell SERVICE=airflow-apiserver
```

## Creating a DAG

Create Python DAG files inside `dags/`. Airflow watches that mounted folder and loads valid DAGs automatically.

Example: `dags/hello_world.py`

```python
from datetime import datetime

from airflow.decorators import dag, task


@dag(
    dag_id="hello_world",
    start_date=datetime(2026, 1, 1),
    schedule=None,
    catchup=False,
    tags=["example"],
)
def hello_world():
    @task
    def say_hello():
        print("Hello from Airflow")

    say_hello()


hello_world()
```

After saving the file, wait for the DAG processor and look for `hello_world` in the Airflow UI.

## Local Python Helpers

Shared Python code can live under `plugins/`, which is mounted into Airflow.

Example structure:

```text
plugins/
  helpers/
    __init__.py
    messages.py
```

Example helper:

```python
def hello_message() -> str:
    return "Hello from helper"
```

Use it from a DAG:

```python
from helpers.messages import hello_message
```

## Tests

Not found. This repository currently has no detected test command or test configuration.

## Evals, Prompts And Notebooks

Not found. No eval files, prompt files or notebooks were detected.

## Troubleshooting

- If `make setup` prints `.env already exists`, it preserved your local file by design.
- If Airflow writes files as root on Linux, check `AIRFLOW_UID` in `.env`.
- If `docker compose config` warns about Docker client config permissions, fix the local Docker config file permissions. That warning is outside this repository.
- If the UI is not ready immediately, check service health with `make ps` and follow logs with `make logs`.

## Security And Cost Notes

- `.env` is ignored by Git and should hold local-only values.
- `.env.example` should not contain real secrets.
- No external AI provider integration was detected, so no AI API cost or token-spend risk was found in this repository.
