# Heroku to AWS EC2 Migration Demo

A complete demonstration of migrating a web application from Heroku's Platform-as-a-Service (PaaS) to AWS EC2 infrastructure with Docker, Nginx, SSL, and automated CI/CD.

## 🎯 Overview

This project showcases a real-world migration scenario where we move from Heroku's managed platform to AWS EC2 for:
- **60-70% cost savings** compared to Heroku
- **Full infrastructure control** and customization
- **Improved performance** with dedicated resources
- **Enhanced security** with custom configurations

## 🏗️ Architecture

### Before: Heroku Setup
```
User → Heroku Router → Dyno (App Container) → Add-ons
```

### After: AWS EC2 Setup
```
User → Route 53 → 
       Application Load Balancer → 
       EC2 Instance → 
       Nginx (Reverse Proxy + SSL) → 
       Docker Container (App)
```

[View detailed architecture diagrams](ARCHITECTURE.md)

## 📦 What's Included

- **Node.js Express Application** - Simple REST API with health checks
- **Docker Configuration** - Multi-stage build for optimized images
- **Nginx Setup** - Reverse proxy with SSL/TLS support
- **GitHub Actions** - Automated CI/CD pipeline
- **EC2 Setup Script** - Automated server configuration
- **Complete Documentation** - Step-by-step guides

## 🚀 Quick Start

### Prerequisites

- AWS Account with EC2 access
- Domain name (for SSL)
- Docker Hub account
- GitHub repository

### Local Development

```bash
# Install dependencies
npm install

# Run locally
npm start

# Or using Docker
docker-compose up --build
```

The app will be available at `http://localhost:3000`

### API Endpoints

- `GET /` - Welcome message and app info
- `GET /health` - Health check endpoint
- `GET /api/info` - Migration details and benefits
- `GET /api/stats` - Server statistics

## 🔧 Deployment to AWS EC2

### Step 1: Launch EC2 Instance

1. Launch an EC2 instance (t3.micro for demo, t3.small for production)
2. Use Amazon Linux 2 or Ubuntu 22.04 LTS
3. Configure Security Group:
   - Port 22 (SSH)
   - Port 80 (HTTP)
   - Port 443 (HTTPS)
4. Create or use existing key pair

### Step 2: Configure EC2 Instance

```bash
# SSH into your instance
ssh -i your-key.pem ec2-user@your-ec2-ip

# Clone this repository
git clone <your-repo-url>
cd demo1-heroku-aws-migration

# Run setup script
chmod +x ec2-setup.sh
./ec2-setup.sh
```

### Step 3: Configure DNS

Point your domain to your EC2 instance's Elastic IP:
```
A Record: your-domain.com → EC2_ELASTIC_IP
A Record: www.your-domain.com → EC2_ELASTIC_IP
```

### Step 4: Setup SSL Certificate

```bash
# Update nginx.conf with your domain
sudo nano nginx.conf

# Get SSL certificate
sudo certbot --nginx -d your-domain.com -d www.your-domain.com
```

### Step 5: Configure GitHub Actions

Add these secrets to your GitHub repository:

- `DOCKER_USERNAME` - Your Docker Hub username
- `DOCKER_PASSWORD` - Your Docker Hub password/token
- `EC2_HOST` - Your EC2 instance public IP or domain
- `EC2_USERNAME` - SSH username (ec2-user or ubuntu)
- `EC2_SSH_KEY` - Your private key content

### Step 6: Deploy

Push to main branch to trigger automatic deployment:

```bash
git add .
git commit -m "Deploy to AWS"
git push origin main
```

## 💰 Cost Comparison

| Service | Heroku | AWS EC2 | Savings |
|---------|--------|---------|---------|
| Basic Tier | $7/month (Hobby) | ~$3.50/month (t3.micro) | 50% |
| Standard | $25-50/month | ~$8-15/month (t3.small) | 60-70% |
| Production | $250+/month | ~$50-100/month (t3.medium) | 60-70% |

**Additional AWS considerations:**
- Data transfer costs (minimal for most apps)
- Elastic IP ($0 while attached)
- Optional: Load Balancer (~$16/month)

[View detailed cost analysis](COST-ANALYSIS.md)

## 🔐 Security Features

- ✅ SSL/TLS encryption with Let's Encrypt
- ✅ Security headers (HSTS, X-Frame-Options, etc.)
- ✅ Non-root Docker container
- ✅ Nginx reverse proxy
- ✅ Health check endpoints
- ✅ GitHub Actions secrets management

## 📊 Monitoring & Maintenance

### Health Checks

```bash
# Check application health
curl http://your-domain.com/health

# Check Docker container status
docker ps

# View logs
docker logs heroku-aws-app
```

### SSL Certificate Renewal

Certbot auto-renewal is configured via Docker Compose. Manual renewal:

```bash
sudo certbot renew
```

## 🔄 Rollback Strategy

If deployment fails:

```bash
# SSH into EC2
ssh -i your-key.pem ec2-user@your-ec2-ip

# List Docker images
docker images

# Run previous version
docker run -d --name heroku-aws-app -p 3000:3000 your-username/heroku-aws-migration:previous-tag
```

## 📚 Documentation

- [Architecture Details](ARCHITECTURE.md)
- [Deployment Guide](DEPLOYMENT.md)
- [Cost Analysis](COST-ANALYSIS.md)

## 🛠️ Technology Stack

- **Runtime**: Node.js 18
- **Framework**: Express.js
- **Containerization**: Docker
- **Web Server**: Nginx
- **SSL**: Let's Encrypt (Certbot)
- **CI/CD**: GitHub Actions
- **Cloud**: AWS EC2

## 📝 License

MIT License - feel free to use this for your own migrations!

## 🤝 Contributing

This is a demo project, but suggestions are welcome! Open an issue or PR.

---

**Migration Status**: ✅ Successfully migrated from Heroku to AWS EC2 with 60% cost savings
