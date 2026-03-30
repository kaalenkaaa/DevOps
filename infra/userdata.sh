#!/bin/bash
set -e

exec > /var/log/user-data.log 2>&1

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y ca-certificates curl gnupg lsb-release

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl enable docker
systemctl start docker

usermod -aG docker ubuntu || true

docker network create nss-network || true
docker volume create mssql_data || true

docker rm -f mssql-db || true

docker run -d \
  --name mssql-db \
  --network nss-network \
  -e SA_PASSWORD='YourStrong!Passw0rd' \
  -e ACCEPT_EULA='Y' \
  -p 1433:1433 \
  -v mssql_data:/var/opt/mssql \
  --restart unless-stopped \
  mcr.microsoft.com/mssql/server:2022-latest

mkdir -p /opt/nss-backend
chown -R ubuntu:ubuntu /opt/nss-backend