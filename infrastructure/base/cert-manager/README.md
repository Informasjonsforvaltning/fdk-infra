# Cert-Manager Infrastructure

This directory contains the cert-manager configuration for internal and public TLS certificates.

## Overview

Cert-manager is a Kubernetes add-on that automates the management and issuance of TLS certificates from various issuing sources. It ensures certificates are valid and up to date, and attempts to renew certificates at an appropriate time before expiry.

## Components

### 1. Namespace
- **cert-manager**: Dedicated namespace for cert-manager components

### 2. Helm Chart
- **cert-manager**: Installed via Helm with security-focused configuration
- **Version**: pinned in `cert-manager.yaml`
- **CRDs**: vendored in `crds.yaml`, not installed by the chart

### 3. Cluster Issuers
- **selfsigned-issuer**: Signs the root of the internal CA
- **internal-ca**: Issues certificates for TLS between the Gateway and backends, such as Keycloak
- **letsencrypt**: Issues certificates for public hosts with ACME HTTP-01 through the Gateways' http listeners
- **letsencrypt-staging**: The same against Let's Encrypt's staging environment, for testing without hitting rate limits

Most public hosts use certificates that External Secrets delivers from Secret
Manager. Each cluster's Let's Encrypt issuers attach the challenge route to one
Gateway's http listener (dev: staging-edge, prod: prod). A Let's Encrypt
Certificate must live in that Gateway's namespace, and its hosts must resolve to
that Gateway.

### 4. Network Policies
- **cert-manager-network-policy**: Restricts network access for security

## Configuration Details

### Security Features
- **Non-root execution**: All pods run as non-root users (UID 1001)
- **Resource limits**: CPU and memory limits defined
- **Pod security**: Follows security best practices
- **Network isolation**: Restricted network access

### Resource Requirements
- **Requests**: 100m CPU, 128Mi memory
- **Limits**: 500m CPU, 512Mi memory
- **Replicas**: 1 (can be scaled based on needs)

## Usage

### Request a Certificate
```yaml
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: my-app-tls
  namespace: my-app
spec:
  secretName: my-app-tls
  issuerRef:
    name: internal-ca
    kind: ClusterIssuer
  dnsNames:
    - my-app.fellesdatakatalog.digdir.no
```

## Deployment

CRDs are vendored in `crds.yaml` and must be re-fetched at the matching version
whenever the chart version changes:

```
curl -fsSL -o infrastructure/base/cert-manager/crds.yaml \
  https://github.com/cert-manager/cert-manager/releases/download/<version>/cert-manager.crds.yaml
```

Upgrade one minor version at a time, as upstream requires. After each step, check
that all Certificates stay `Ready` and that `notAfter`/`renewalTime` are unchanged,
so nothing is re-issued needlessly.

Cert-manager is deployed via Flux CD:

- **Development**: `infrastructure/dev/cert-manager.yaml`
- **Production**: `infrastructure/prod/cert-manager.yaml`

## Monitoring

- **Health checks**: Available via cert-manager API
- **Metrics**: Prometheus metrics on port 9402
- **Logs**: Available via kubectl logs

## Troubleshooting

### Check cert-manager status
```bash
kubectl get pods -n cert-manager
kubectl get clusterissuers
kubectl get certificates -A
```

### Check certificate status
```bash
kubectl describe certificate my-app-tls -n my-app
kubectl describe certificaterequest -n my-app
```

### Check issuer status
```bash
kubectl describe clusterissuer internal-ca
```

## Security Notes

- **Private keys**: Stored securely in Kubernetes secrets
- **Automatic renewal**: Certificates auto-renew before expiry
