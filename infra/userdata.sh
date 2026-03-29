#!/bin/bash

# Update system
apt update -y

# Install dependencies
apt install -y nodejs npm git

# Go to home directory
# shellcheck disable=SC2164
cd /home/ubuntu

# Clone your app
git clone https://gitlab.com/sealy/simple-webapp.git

# Enter project
# shellcheck disable=SC2164
cd simple-webapp

# Install dependencies
npm install

# Start app in background
npm start &