# Docker workflows for trigram-search-demo, modeled on rails-blueprint.
# Dev recipes are plain; production recipes are prefixed with `prod-`.
# BASE_IMAGE defaults to the shared ruby-rails image; override the registry with:
#   export ALIYUN_JSWORK_REGISTRY_PREFIX=<registry>/<namespace>

COMPOSE_DEV := "docker-compose.dev.yml"
COMPOSE_PROD := "docker-compose.prod.yml"
APP_NAME := "trigram-search-demo"

_default:
    @just --list

alias dw := down

# ---------- dev ----------

# Build the development image
build *flags:
    docker compose -f {{COMPOSE_DEV}} build {{flags}}

# Start dev environment, e.g. just up --build
up *flags:
    docker compose -f {{COMPOSE_DEV}} up -d {{flags}}

# Show dev container status
ps *flags:
    docker compose -f {{COMPOSE_DEV}} ps {{flags}}

# Tail dev logs, e.g. just logs web
logs *services:
    docker compose -f {{COMPOSE_DEV}} logs -f {{services}}

# Open a shell in the dev container
sh:
    docker compose -f {{COMPOSE_DEV}} exec web sh

# Run the test suite inside the dev container
test:
    docker compose -f {{COMPOSE_DEV}} run --rm -e RAILS_ENV=test web sh -c "rm -f tmp/pids/server.pid && ./bin/rails db:prepare && ./bin/rails test"

# Stop dev environment
down:
    docker compose -f {{COMPOSE_DEV}} down

# ---------- production ----------

# Build the production image
prod-build:
    docker compose -f {{COMPOSE_PROD}} build

# Start production stack
prod-up *flags:
    docker compose -f {{COMPOSE_PROD}} up -d {{flags}}

# Show production container status
prod-ps *flags:
    docker compose -f {{COMPOSE_PROD}} ps {{flags}}

# Tail production logs
prod-logs *services:
    docker compose -f {{COMPOSE_PROD}} logs -f {{services}}

# Stop production stack
prod-down:
    docker compose -f {{COMPOSE_PROD}} down
