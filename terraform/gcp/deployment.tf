resource "google_compute_instance" "gateway_devops" {
    name         = "web-server-devops"
    machine_type = var.gcp_machine_micro

    boot_disk {
        initialize_params {
            image = var.gcp_disk_image # ubuntu 24
            size = var.gcp_disk_size # 20 giga
            type = var.gcp_disk_type # balanced
        }
    }
    
    allow_stopping_for_update = true 
    tags = [
        "lb-health-check", # Load balance health check dari GCP
        "allow-all-range", # Bisa di akses semua
        "gateway"
    ]

    network_interface {
        network = local.network
        access_config {
            nat_ip = google_compute_address.gateway_static_ip.address
        }
    }
}

resource "google_compute_instance" "db_devops" {
    name         = "db-devops"
    machine_type = var.gcp_machine_medium

    boot_disk {
        initialize_params {
            image = var.gcp_disk_image # ubuntu 24
            size = var.gcp_disk_size # 20 giga
            type = var.gcp_disk_type # balanced
        }
    }
    
    allow_stopping_for_update = true 
    tags = [
            "lb-health-check", # Load balance health check dari GCP
            "allow-internal",
            "db-server"
        ]

    network_interface {
        network = local.network
    }

    service_account {
        email = google_service_account.backup_service.email

        scopes = [
            "https://www.googleapis.com/auth/cloud-platform"
            ]
    }
}

resource "google_compute_instance" "appserver_devops" {
    count        = 2
    name         = "appserver-devops-${count.index + 1}"
    machine_type = var.gcp_machine_small

    boot_disk {
        initialize_params {
            image = var.gcp_disk_image # ubuntu 24
            size = var.gcp_disk_size # 20 giga
            type = var.gcp_disk_type # balanced
        }
    }
    
    allow_stopping_for_update = true 
    tags = [
            "lb-health-check", # Load balance health check dari GCP
            "allow-internal",
            "app-server"
        ]

    network_interface {
        network = local.network
    }

    service_account {
        email = google_service_account.backup_service.email

        scopes = [
            "https://www.googleapis.com/auth/cloud-platform"
            ]
    }
}