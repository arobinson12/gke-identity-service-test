# Create a highly permissive ClusterRole
resource "kubernetes_cluster_role_v1" "highly_permissive" {
  metadata {
    name = "highly-permissive"
  }

  rule {
    api_groups = ["*"]
    resources  = ["*"]
    verbs      = ["*"]
  }
}

# Bind the ClusterRole to the user "testuser"
resource "kubernetes_cluster_role_binding_v1" "testuser_binding" {
  metadata {
    name = "testuser-binding"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role_v1.highly_permissive.metadata[0].name
  }

  subject {
    kind      = "User"
    name      = "testuser"
    api_group = "rbac.authorization.k8s.io"
  }
}
