#!/bin/bash

# AWS EC2 Setup Script for Heroku Migration
# This script sets up a fresh EC2 instance for running the application

set -e

echo "🚀 Starting EC2 Instance Setup..."

# Update system packages
echo "📦 Updating system packages..."
sudo yum update -y || sudo apt-get update -y

# Install Docker
echo "🐳 Installing Docker..."
if [ -f /etc/redhat-release ]; then
    # Amazon Linux / Red Hat
    sudo yum install -y docker
    sudo systemctl start docker
    sudo systemctl enable docker
else
    # Ubuntu / Debian
    sudo apt-get install -y docker.io
    sudo systemctl start docker
    sudo systemctl enable docker
fi

# Add current user to docker group
sudo usermod -aG docker $USER

# Install Docker Compose
echo "📦 Installing Docker Compose..."
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install Nginx
echo "🌐 Installing Nginx..."
if [ -f /etc/redhat-release ]; then
    sudo amazon-linux-extras install nginx1 -y || sudo yum install nginx -y
else
    sudo apt-get install -y nginx
fi

# Start and enable Nginx
sudo systemctl start nginx
sudo systemctl enable nginx

# Install Certbot for SSL
echo "🔐 Installing Certbot..."
if [ -f /etc/redhat-release ]; then
    sudo yum install -y certbot python3-certbot-nginx
else
    sudo apt-get install -y certbot python3-certbot-nginx
fi

# Create application directory
echo "📁 Creating application directory..."
sudo mkdir -p /opt/app
sudo chown $USER:$USER /opt/app

# Configure firewall
echo "🔥 Configuring firewall..."
if command -v firewall-cmd &> /dev/null; then
    sudo firewall-cmd --permanent --add-service=http
    sudo firewall-cmd --permanent --add-service=https
    sudo firewall-cmd --reload
fi

# Display Docker version
echo "✅ Docker version:"
docker --version

# Display Docker Compose version
echo "✅ Docker Compose version:"
docker-compose --version

echo ""
echo "✅ EC2 setup complete!"
echo ""
echo "Next steps:"
echo "1. Configure your domain DNS to point to this EC2 instance"
echo "2. Update nginx.conf with your domain name"
echo "3. Run: sudo certbot --nginx -d your-domain.com -d www.your-domain.com"
echo "4. Deploy your application using GitHub Actions or manually"
echo ""
echo "Note: You may need to log out and back in for Docker group changes to take effect"
