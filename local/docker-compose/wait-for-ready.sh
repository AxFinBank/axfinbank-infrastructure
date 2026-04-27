#!/usr/bin/env bash
# Blocks until the core dependencies are healthy. Run after `docker compose up -d`.
set -euo pipefail

echo "Waiting for postgres..."
until docker exec axfinbank-postgres pg_isready -U axfinbank > /dev/null 2>&1; do sleep 1; done

echo "Waiting for redis..."
until docker exec axfinbank-redis redis-cli ping > /dev/null 2>&1; do sleep 1; done

echo "Waiting for kafka..."
until docker exec axfinbank-kafka /opt/kafka/bin/kafka-broker-api-versions.sh --bootstrap-server localhost:9092 > /dev/null 2>&1; do
  sleep 2
done

echo "Waiting for keycloak (up to 120s)..."
for _ in $(seq 1 60); do
  if curl -sf http://localhost:8088/realms/axfinbank > /dev/null 2>&1; then
    break
  fi
  sleep 2
done

echo "All dependencies are ready."
