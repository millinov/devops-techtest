terraform {
    required_providers {
        google = {
        source  = "hashicorp/google"
        version = "~> 7.0"
        }
    }
}

resource "google_compute_network" "devops_network" {
    name = "devops-techtest-network"
}

resource "google_compute_address" "gateway_static_ip" {
    name   = "gateway-static-ip"
    region = var.gcp_region
    address_type = "EXTERNAL"
}

resource "google_compute_router" "router_devops" {
  name    = "devops-techtest-router"
  region  = var.gcp_region
  network = local.network
}

resource "google_compute_router_nat" "devops_nat" {
  name   = "devops-techtest-nat"
  router = google_compute_router.router_devops.name
  region = var.gcp_region

  nat_ip_allocate_option = "AUTO_ONLY"

  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

resource "google_compute_project_metadata" "metadata_devops" {
  metadata = {
        ssh-keys = "${var.ssh_user}:${file(var.ssh_pub_key)}"
  }
}