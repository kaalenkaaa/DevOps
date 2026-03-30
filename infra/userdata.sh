#!/bin/bash
set -e

exec > /var/log/user-data.log 2>&1

echo "===== START ====="

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y ca-certificates curl gnupg git lsb-release openssh-client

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

echo "Docker installed"

# Login to GitLab Registry (secure)
echo "${gitlab_token}" | docker login registry.gitlab.com -u "${gitlab_username}" --password-stdin

# Image
IMAGE="registry.gitlab.com/saxionnl/hbo-ict/2.3-devops/2025-2026/exam-regular/25/backend:${image_tag}"

# Pull latest image
docker pull $IMAGE

# Remove old container if exists
docker rm -f backend || true

# Run container
docker run -d --restart always -p 80:8000 --name backend $IMAGE

echo "===== DONE ====="