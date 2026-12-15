locals {
    network = google_compute_network.devops_network.id

    ports = [
        "22",        # Buat port SSH
        "80",        # Buat HTTP
        "443",       # Buat https
        "3000",      # Buat aplikasi dan grafana
        "3306",      # Buat MySQL
        "5000",      # Buat backend aplikasi
        "9090",      # Buat Prometheus
        "8080",      # Buat cAdvisor
        "9100",      # Buat Node Exporter
        "50000"      # Buat Jenkins
    ]
}