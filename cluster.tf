resource "google_container_cluster" "primary" {
  provider = google-beta
  name     = "gke-ais-cluster"
  # Zonal cluster
  location = "${var.region}-a"
  
  remove_default_node_pool = true
  initial_node_count       = 1

  network    = local.network_name
  subnetwork = google_compute_subnetwork.gke_subnet.name

  # Enable Workload Identity
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  master_authorized_networks_config {
    cidr_blocks {
      cidr_block   = "0.0.0.0/0"
      display_name = "Public Access"
    }
  }

  # GKE Identity Service
  identity_service_config {
    enabled = true
  }

  depends_on = [
    google_project_service.apis,
    google_compute_router_nat.nat
  ]
}

resource "google_container_node_pool" "primary_nodes" {
  name       = "primary-node-pool"
  location   = "${var.region}-a"
  cluster    = google_container_cluster.primary.name
  node_count = 2

  node_config {
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
    machine_type = "e2-medium"
    
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }
}
