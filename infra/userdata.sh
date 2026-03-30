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
#
#mkdir -p /home/ubuntu/.ssh
#chmod 700 /home/ubuntu/.ssh
#
#cat <<EOF > /home/ubuntu/.ssh/id_ed25519
#${gitlab_private_key}
#EOF
#
#chmod 600 /home/ubuntu/.ssh/id_ed25519
#chown -R ubuntu:ubuntu /home/ubuntu/.ssh
#
#ssh-keyscan gitlab.com >> /home/ubuntu/.ssh/known_hosts
#chown ubuntu:ubuntu /home/ubuntu/.ssh/known_hosts
#chmod 644 /home/ubuntu/.ssh/known_hosts
#
#rm -rf /home/ubuntu/25
#
#cd /home/ubuntu
#
#echo "Cloning repo via SSH..."
#sudo -u ubuntu GIT_SSH_COMMAND='ssh -i /home/ubuntu/.ssh/id_ed25519 -o StrictHostKeyChecking=yes' \
#  git clone git@gitlab.com:saxionnl/hbo-ict/2.3-devops/2025-2026/exam-regular/25.git
#
#cd /home/ubuntu/25
#
#echo "Starting docker..."
#sudo docker compose up -d --build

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