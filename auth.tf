# Using local-exec

resource "null_resource" "apply_client_config" {
  triggers = {
    cluster_endpoint = google_container_cluster.primary.endpoint
    client_id        = var.oidc_client_id
    issuer_uri       = var.oidc_issuer_uri
  }

  provisioner "local-exec" {
    command = <<EOT
      gcloud container clusters get-credentials ${google_container_cluster.primary.name} --region ${var.region} --project ${var.project_id}
      
      cat <<EOF | kubectl apply -f -
apiVersion: authentication.gke.io/v2alpha1
kind: ClientConfig
metadata:
  name: default
  namespace: kube-public
spec:
  name: ${google_container_cluster.primary.name}
  server: https://${google_container_cluster.primary.endpoint}
  authentication:
  - name: oidc
    oidc:
      clientID: ${var.oidc_client_id}
      clientSecret: ${var.oidc_client_secret}
      issuerURI: ${var.oidc_issuer_uri}
      userClaim: ${var.oidc_user_claim}
      groupsClaim: ${var.oidc_groups_claim}
      userPrefix: "-"
      kubectlRedirectURI: http://localhost:10000/callback
      cloudConsoleRedirectURI: https://console.cloud.google.com/kubernetes/oidc
      scopes: openid email profile offline_access groups
EOF
    EOT
  }

  depends_on = [
    google_container_cluster.primary,
    google_container_node_pool.primary_nodes
  ]
}
