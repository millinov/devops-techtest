locals {
    network = google_compute_network.devops_network.id

    ports = [
        "22",        # Buat port SSH
        "80",        # Buat HTTP
        "443",       # Buat https
        "3000",      # Buat aplikasi dan grafana
        "5000",      # Buat backend aplikasi
        "9090",      # Buat Prometheus
        "9100",      # Buat Node Exporter
    ]
}