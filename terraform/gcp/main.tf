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

resource "google_project_service" "storage_api" {
    project = var.gcp_project_name
    service = "storage.googleapis.com"

    disable_on_destroy = false
}

resource "google_storage_bucket" "backup_bucket" {
  name          = "wayshub-backups"
  location      = "ASIA-SOUTHEAST2"
  storage_class = "STANDARD"

  uniform_bucket_level_access = true

  lifecycle_rule {
    action {
      type = "Delete"
    }

    condition {
      age = 7
    }
  }

  depends_on = [
    google_project_service.storage_api
  ]
}

resource "google_service_account" "backup_service" {
  account_id   = "wayshub-backup"
  display_name = "Wayshub Backup Service Account"
}

resource "google_storage_bucket_iam_member" "backup_access" {
  bucket = google_storage_bucket.backup_bucket.name

  role   = "roles/storage.objectUser"
  member = "serviceAccount:${google_service_account.backup_service.email}"
}

resource "google_storage_bucket_iam_member" "backup_bucket_viewer" {
  bucket = google_storage_bucket.backup_bucket.name

  role   = "roles/storage.bucketViewer"
  member = "serviceAccount:${google_service_account.backup_service.email}"
}

output "backup_bucket_name" {
  value = google_storage_bucket.backup_bucket.name
}

output "backup_service_account" {
  value = google_service_account.backup_service.email
}