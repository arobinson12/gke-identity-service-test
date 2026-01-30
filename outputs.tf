output "cluster_name" {
  value = google_container_cluster.primary.name
}

output "cluster_endpoint" {
  value = google_container_cluster.primary.endpoint
}

output "vpc_name" {
  value = local.network_name
}

output "subnet_name" {
  value = google_compute_subnetwork.gke_subnet.name
}
