resource "google_compute_instance" "monitor_devops" {
    name         = "monitor-devops"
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
            "gateway",
            "monitor-server"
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

resource "google_compute_instance" "cicd_devops" {
    name         = "cicd-devops"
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
            "allow-internal"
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