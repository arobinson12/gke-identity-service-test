# GKE Identity Service Terraform

This project creates a private GKE cluster (2 nodes) with Native GKE Identity Service (AIS) preconfigured for OIDC.

## Prerequisites

- Terraform >= 1.0
- Google Cloud SDK (gcloud) installed
- A Google Cloud Project

## Usage

1. Copy `terraform.tfvars.example` to `terraform.tfvars`:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Edit `terraform.tfvars` with your Project ID, OIDC details, and optional VPC name.
3. Init and Apply:
   ```bash
   terraform init
   terraform apply
   ```

## Networking

- If `vpc_name` is empty, a new VPC is created.
- A new subnet `gke-ais-subnet-<random>` is always created for the cluster.
- Cloud NAT is enabled.
- The Cluster Endpoint is **Public**. You can access the API server from the internet (controlled by Master Authorized Networks, currently set to 0.0.0.0/0).

## Identity Service & Auth

- **Native GKE Identity Service** is enabled.
- **ClientConfig**: Defines OIDC parameters with `kubectlRedirectURI` set to `http://localhost:10000/callback`.
- **Scopes**: Includes `offline_access` to support refresh tokens (e.g., for Okta).
- **RBAC**: A highly permissive `ClusterRole` is bound to the user `testuser`.

### How to Login

Once connected to the private network:

1. Retrieve the login config:
   ```bash
   kubectl get clientconfig default -n kube-public -o yaml > login-config.yaml
   ```
   *(Or download it from the cluster if you have admin access)*

2. Authenticate using `kubectl oidc`:
   ```bash
   kubectl oidc login --cluster=gke-ais-cluster --login-config=login-config.yaml
   ```

3. Follow the browser prompt (authentication will redirect to localhost:10000).
