# Technical Test_DevOps Engineer_Divistant 2026

Buat pengerjaan saya akan jelaskan dari step-by-step cara pengerjaan saya

[Link Aplikasi](https://millinov.studentdumbways.my.id/)  

[Link Grafana](https://grafana.millinov.studentdumbways.my.id/)

## Pertama, setup terraform

![alt text](image/file-terraform.png)

Saya membuat folder terraform seperti diatas dengan namanya dibagi sesuai kebutuhan

[Bisa lihat disini](terraform/gcp/)

Aku setup network, static ip, bucket buat back up dll. di main, sisanya itu penempatan VM instance saja dan firewall.

Aku membuat beberapa firewall untuk jalur akses, seperti semua VM tanpa public IP hanya bisa diakses melalui gateway/VM yang ada nginx dll.

Ini kurang lebih gambarannya:  
![alt text](image/firewalls.png)  
![alt text](image/locals.png)

Untuk lebih lanjutnya bisa lihat kodingannya

Semua VM menggunakan ubuntu-os-cloud/ubuntu-minimal-2404-lts-amd64

Ini gambaran akhir setelah saya apply terraformnya:  
![alt text](image/vm-instances.png)

## Kedua, setup Ansible

[Inventory Ansible](ansible/Inventory)

Saya buat inventorynya rapih dan ada parent-children grouping juga untuk kebutuhan saya  

Untuk Playbooknya:

![alt text](image/playbook-files.png)

- add-user : Add User finaltask-miral ke semua VM
- app-deploy : Deploy aplikasi Frontend & Backend aplikasi ke Appserver
- db-deploy : Deploy mysql ke server database
- db-backup : Setup backup database dan buat jadi cron
- jenkins-deploy: Deploy Jenkins ke server jenkins
- jenkins-password: Temp playbook karena saya lupa copy paste password yangg diberikan jenkins
- monitor-deploy: Deploy Prometheus & Grafana ke server monitoring
- monitor-restart-prom: Restart prometheus dan apply config baru jika ada rev-proxy yang dirubah
- web-certificate: Install certbot dan bikin SSL Wildcard Certificate
- web-node-deploy: Deploy Node-Exporter* di web-server

*Semua deploy ada node exporter tapi web dibedakan karena nginxnya native dan tidak melalui docker jadi perlu diinstall dockernya

Untuk group_vars aku bagi-bagi seperti [ini](ansible/group_vars/)

Ada juga tasks yang dibuat jaga-jaga akan digunakan di beberapa playbook:

![alt text](image/playbook-tasks.png)

- install-certbot : Ini untuk menginstall certbot untuk ssl certificate
- install-docker: Menginstall docker di VM tersebut
- install-git: Menginstall git di VM tersebut
- update-upgrade: sudo apt update && upgrade

Aplikasinya saya menggunakan aplikasi dummy yang pernah di berikan kepada saya bernama Wayshub

## Ketiga, Setup Pipeline & Deploy aplikasi

Untuk step by step saya bagaimana saya melakukan ini:

1. Setup plugins dll di Jenkins (SSH Agent, Github Webhook, Discord/Telegram notif, etc.)
2. Buat pipelinenya (Checkout -> Build -> Testing -> Deploy & Migrate -> Notif berhasil/gagal build pipeline ini)
3. Jika aplikasi sudah jalan, setup reverse proxy dan ssl

Dockerfile:

- [Frontend](wayshub/frontend/Dockerfile)
- [Backend](wayshub/backendv/Dockerfile)

Jenkinsfile:

- [Frontend](wayshub/frontend/Jenkinsfile)
- [Backend](wayshub/backendv/Jenkinsfile)

Notifikasi jalannya pipeline akan di kirim ke discord:  

![alt text](image/discord.png)

Untuk setup ssl certificate, dari playbook web-certificate ada alamat directory certificate, saya copy-paste itu ke .conf reverse proxy aplikasi, berikut contohnya:

![alt text](image/cert-example.png)

## Ke-empat, setup monitoring

![alt text](image/monitor-compose.png)

Monitoring deploy ada Grafana, Prometheus dan juga Loki yang tidak kelihatan, fullnya bisa lihat di [sini](ansible/files/monitoring-compose.yaml)

Node exporter dan cAdvisore juga di taro di setiap docker composer, begitu juga Grafana Alloy di beberapa VM:  
![alt text](image/node-exp.png)  
Bisa cek seluruhnya di [sini](ansible/files)

Untuk prometheus config sekarang isinya lebih banyak, ini gambaran isinya  
![alt text](image/prom-conf.png)  
Bisa cek seluruhnya di [sini](ansible/files/prometheus.yaml)

Ini dashboard grafana:  
![alt text](image/grafana-1.png)  
![alt text](image/grafana-2.png)  
![alt text](image/grafana-3.png)  
![alt text](image/grafana-4.png)

## Keenam, setup backup

Untuk kali ini saya setup backup hanya di database karena waktu pengerjaan saya berkurang karena urusan dan lain hal.
Saya menggunakan google storage bucket untuk penyimpanan backup yang bisa diakses oleh VM database

![alt text](image/google-bucket.png)  

![alt text](image/google-bucket-2.png)

Kemudian saya setup file exec .sh untuk mem-backup database yang kemudian saya bikin jadi cron di Ansible yang aka di eksekusi setiap jam 11 malam

![alt text](image/backup-setup-1.png)  

![alt text](image/backup-setup-2.png)

Jika aplikasi backendnya juga menampung data, saya tinggal perlu buat execnya juga dan di buat cronnya lagi

