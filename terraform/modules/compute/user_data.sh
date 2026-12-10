#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y docker docker-compose-plugin git

systemctl enable --now docker
usermod -aG docker ec2-user

cd /home/ec2-user
git clone --branch "${repo_branch}" "${repo_url}" moodle-app
chown -R ec2-user:ec2-user /home/ec2-user/moodle-app

cd /home/ec2-user/moodle-app

cat > .env <<'ENV'
MOODLE_DATABASE_HOST=${rds_address}
MOODLE_DATABASE_PORT=${rds_port}
MOODLE_DATABASE_NAME=${db_name}
MOODLE_DATABASE_USER=${db_username}
MOODLE_DATABASE_PASSWORD="${db_password}"
ENV

cat > docker-compose.cloud.yml <<'COMPOSE'
services:
  moodle:
    build:
      context: .
    ports:
      - "80:80"
    env_file:
      - .env
    restart: unless-stopped
COMPOSE

chown ec2-user:ec2-user .env docker-compose.cloud.yml
docker compose -f docker-compose.cloud.yml up -d --build
