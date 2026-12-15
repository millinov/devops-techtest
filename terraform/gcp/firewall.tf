resource "google_compute_firewall" "network_rules" {
    name        = "allow-internal"
    network     = local.network
    priority = 2000

    direction = "INGRESS"

    allow {
        protocol = "tcp"
        ports = local.ports
    }

    source_tags = ["gateway"]
    target_tags = ["allow-internal"]
}

resource "google_compute_firewall" "db_rules" {
    name        = "allow-to-db"
    network     = local.network
    priority = 3000

    direction = "INGRESS"

    allow {
        protocol = "tcp"
        ports = local.ports
    }

    source_tags = ["app-server"]
    target_tags = ["db-server"]
}

resource "google_compute_firewall" "alloy_rules" {
    name        = "allow-to-monitor"
    network     = local.network
    priority = 3000

    direction = "INGRESS"

    allow {
        protocol = "tcp"
        ports = local.ports
    }

    source_tags = ["app-server"]
    target_tags = ["monitor-server"]
}

resource "google_compute_firewall" "app_rules" {
    name        = "allow-all-range"
    network     = local.network
    description = "So VM can be accessed by all"
    priority = 1000

    allow {
        protocol = "tcp"
        ports = local.ports
    }

    source_ranges = ["0.0.0.0/0"]
    
    target_tags = ["allow-all-range"]
}