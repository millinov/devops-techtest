resource "google_compute_firewall" "network_rules" {
    name        = "allow-internal"
    network     = local.network
    priority = 2000

    direction = "INGRESS"

    allow {
        protocol = "tcp"
        ports = local.ports
    }

    source_ranges = ["gateway"]
    target_tags = ["allow-internal"]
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