# axfinbank-infrastructure

All infrastructure-as-code for the AxFinBank platform: Terraform (cloud), Helm
(per-service packaging), Kustomize (env overlays), ArgoCD (GitOps), and a
local `docker-compose` stack for development.

## Layout

```
terraform/
  modules/                Reusable cloud primitives (vpc, eks, rds, redis, msk)
  envs/{dev,staging,prod} Environment root modules — one tfstate per env
helm/
  axfinbank-service/      Generic Helm chart used by every Spring Boot service
  umbrella/               Umbrella chart wiring all services together
k8s/
  base/                   Kustomize base manifests (namespace, configmaps, secrets templates)
  overlays/{dev,staging,prod}
argocd/
  applications/           ArgoCD Application CRs (app-of-apps pattern)
local/
  docker-compose/         Local dev stack: postgres, redis, kafka, keycloak, prometheus, grafana, jaeger
  keycloak/               Realm export for the `axfinbank` realm
  grafana-dashboards/     JSON dashboards auto-loaded by local Grafana
scripts/                  Bootstrap + helper scripts
```

## Quickstart (local)

```bash
cd local/docker-compose
docker compose up -d
./wait-for-ready.sh           # blocks until postgres + kafka + keycloak are healthy
```

Then, from each service directory, run `mvn spring-boot:run`. See
`scripts/run-all-services.sh` for a convenience launcher (uses tmux).

Ports:

| Service                     | Port |
|-----------------------------|------|
| Postgres                    | 5432 |
| Redis                       | 6379 |
| Kafka (PLAINTEXT)           | 9092 |
| Kafka UI                    | 8085 |
| Keycloak                    | 8088 |
| Prometheus                  | 9090 |
| Grafana                     | 3000 |
| Jaeger UI                   | 16686 |
| axfinbank-api-gateway       | 8090 |
| axfinbank-cbs-ledger            | 8081 |
| axfinbank-cbs-accounts          | 8082 |
| axfinbank-cbs-transactions      | 8083 |

## Naming

All resources follow `docs/naming-conventions.md`:
- K8s resources: `axfinbank-{service}`
- Namespaces: `axfinbank-{env}`
- Docker images: `axfinbank/{service}:{version}`
- Kafka topics: `axfinbank.{domain}.{event}`
- DB names: `axfinbank_{service}`
- Env vars: `AXFINBANK_*`
