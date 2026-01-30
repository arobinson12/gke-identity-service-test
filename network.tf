locals {
  network_self_link = var.vpc_name == "" ? google_compute_network.created_vpc[0].self_link : data.google_compute_network.existing_vpc[0].self_link
  network_name      = var.vpc_name == "" ? google_compute_network.created_vpc[0].name : data.google_compute_network.existing_vpc[0].name
}

# Create VPC if no name provided
resource "google_compute_network" "created_vpc" {
  count                   = var.vpc_name == "" ? 1 : 0
  name                    = "gke-network-${random_id.suffix.hex}"
  auto_create_subnetworks = false
}

# Data source for existing VPC
data "google_compute_network" "existing_vpc" {
  count = var.vpc_name != "" ? 1 : 0
  name  = var.vpc_name
}

resource "random_id" "suffix" {
  byte_length = 4
}

# Always create the subnet for GKE
resource "google_compute_subnetwork" "gke_subnet" {
  name          = "gke-ais-subnet-${random_id.suffix.hex}"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = local.network_self_link
  
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.1.0.0/16"
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.2.0.0/20"
  }

  depends_on = [google_compute_network.created_vpc]
}

resource "google_compute_router" "router" {
  name    = "gke-router-${random_id.suffix.hex}"
  region  = var.region
  network = local.network_self_link
}

resource "google_compute_router_nat" "nat" {
  name                               = "gke-nat-${random_id.suffix.hex}"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
