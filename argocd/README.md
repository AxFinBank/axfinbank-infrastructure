# ArgoCD — GitOps configuration

Uses the **app-of-apps** pattern: a single parent `Application` (`axfinbank-root`)
syncs every per-env child `Application` from `applications/`.

## Bootstrap

```bash
kubectl create ns argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -n argocd -f root-app.yaml
```

ArgoCD will then read `applications/` from this repo and deploy everything
declaratively. All further changes are `git push`, never `kubectl apply`.

## Layout

```
root-app.yaml             Parent app-of-apps Application
applications/
  axfinbank-dev.yaml      Umbrella Helm chart → axfinbank-dev namespace
  axfinbank-staging.yaml  Umbrella Helm chart → axfinbank-staging namespace
  axfinbank-prod.yaml     Umbrella Helm chart → axfinbank-prod namespace
  platform-base-dev.yaml  Kustomize base (namespace + netpols) for dev
  platform-base-prod.yaml Kustomize base for prod
```
