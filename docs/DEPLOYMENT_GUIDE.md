# Production Deployment Guide

This guide walks you through deploying the Cartoon Avatar application to a standard Linux VPS (Ubuntu 22.04 LTS / 24.04 LTS) using Docker Compose and Nginx with SSL.

---

## Prerequisites
* Linux VPS (Ubuntu) with at least 4GB RAM (needed due to PyTorch model processing).
* A registered Domain Name (e.g. `api.yourdomain.com`).
* Ports `80` and `443` open on the host firewall.

---

## Step 1: Install Docker & Compose

Run the official Docker installation script:
```bash
sudo apt update && sudo apt upgrade -y
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
newgrp docker
```

Verify installation:
```bash
docker --version
docker compose version
```

---

## Step 2: Clone the Project & Set Up Environment

1. Clone your project code to `/opt/cartoon-avatar`:
```bash
sudo git clone <your-repo-url> /opt/cartoon-avatar
sudo chown -R $USER:$USER /opt/cartoon-avatar
cd /opt/cartoon-avatar
```

2. Copy and configure the production environment variables:
```bash
cp .env.example .env
nano .env
```

Ensure you update:
* `REPLICATE_API_TOKEN`: Your secret Replicate key.
* `MONGO_INITDB_ROOT_PASSWORD`: A strong random password.
* `MONGODB_URI`: Make sure the password in the URI matches `MONGO_INITDB_ROOT_PASSWORD`.
* `BASE_URL`: Set this to `https://api.yourdomain.com` (your HTTPS domain).

---

## Step 3: Deploy the Services

Build and launch the containers in detached production mode:
```bash
docker compose -f docker-compose.yml -f docker-compose.prod.yml up --build -d
```

Check running containers:
```bash
docker compose ps
```

Monitor logs:
```bash
docker compose logs -f
```

---

## Step 4: Configure Nginx & SSL

1. Install Nginx and Certbot on the host machine:
```bash
sudo apt install nginx certbot python3-certbot-nginx -y
```

2. Configure Nginx as a reverse proxy. Create `/etc/nginx/sites-available/cartoon-avatar`:
```nginx
server {
    listen 80;
    server_name api.yourdomain.com;

    client_max_body_size 15M;

    location / {
        proxy_pass http://127.0.0.1:8029; # Forward to the Nginx docker container port
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

3. Enable the site and restart Nginx:
```bash
sudo ln -s /etc/nginx/sites-available/cartoon-avatar /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

4. Obtain an SSL certificate using Let's Encrypt:
```bash
sudo certbot --nginx -d api.yourdomain.com
```
Certbot will automatically configure the SSL redirects and manage certificate renewal.

---

## Step 5: Backup & Restore

### Database Backup
Create a script `/opt/cartoon-avatar/backup.sh`:
```bash
#!/bin/bash
BACKUP_DIR="/opt/cartoon-avatar/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
mkdir -p $BACKUP_DIR

docker compose exec -T mongodb mongodump \
  --username admin \
  --password <your_db_password> \
  --archive=$BACKUP_DIR/db_backup_$TIMESTAMP.gz \
  --gzip

# Prune old backups (older than 14 days)
find $BACKUP_DIR -type f -name "*.gz" -mtime +14 -delete
```

### Database Restore
To restore from an archive:
```bash
docker compose exec -i mongodb mongorestore \
  --username admin \
  --password <your_db_password> \
  --archive --gzip < /opt/cartoon-avatar/backups/db_backup_xxxx.gz
```
