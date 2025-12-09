# Step-by-Step Deployment Guide

This guide walks you through deploying the application from Heroku to AWS EC2.

## Prerequisites Checklist

- [ ] AWS Account with billing enabled
- [ ] Domain name registered
- [ ] Docker Hub account
- [ ] GitHub account
- [ ] SSH client installed
- [ ] Basic terminal/command line knowledge

## Phase 1: AWS Infrastructure Setup

### Step 1.1: Launch EC2 Instance

1. **Login to AWS Console**
   - Navigate to EC2 Dashboard
   - Select your preferred region (e.g., us-east-1)

2. **Launch Instance**
   ```
   Click "Launch Instance"
   Name: heroku-migration-demo
   AMI: Amazon Linux 2023 or Ubuntu 22.04 LTS
   Instance Type: t3.small (or t3.micro for testing)
   ```

3. **Configure Key Pair**
   - Create new key pair or use existing
   - Download `.pem` file and save securely
   - Set permissions (Linux/Mac):
     ```bash
     chmod 400 your-key.pem
     ```

4. **Configure Security Group**
   
   Create or select security group with these rules:
   
   | Type | Protocol | Port | Source |
   |------|----------|------|--------|
   | SSH | TCP | 22 | Your IP |
   | HTTP | TCP | 80 | 0.0.0.0/0 |
   | HTTPS | TCP | 443 | 0.0.0.0/0 |

5. **Configure Storage**
   - 8 GB minimum (16 GB recommended)
   - GP3 volume type for better performance

6. **Launch Instance**
   - Review and launch
   - Wait for instance state to be "running"
   - Note the Public IPv4 address

### Step 1.2: Allocate Elastic IP

1. Navigate to Elastic IPs in EC2 Dashboard
2. Click "Allocate Elastic IP address"
3. Click "Associate Elastic IP address"
4. Select your EC2 instance
5. Note the Elastic IP for DNS configuration

## Phase 2: Server Configuration

### Step 2.1: SSH into EC2 Instance

```bash
# For Amazon Linux
ssh -i your-key.pem ec2-user@YOUR_ELASTIC_IP

# For Ubuntu
ssh -i your-key.pem ubuntu@YOUR_ELASTIC_IP
```

### Step 2.2: Run Setup Script

```bash
# Update system first
sudo yum update -y  # Amazon Linux
# or
sudo apt update && sudo apt upgrade -y  # Ubuntu

# Clone the repository
git clone https://github.com/YOUR_USERNAME/demo1-heroku-aws-migration.git
cd demo1-heroku-aws-migration

# Make setup script executable
chmod +x ec2-setup.sh

# Run setup script
./ec2-setup.sh

# IMPORTANT: Log out and back in for Docker group changes
exit
ssh -i your-key.pem ec2-user@YOUR_ELASTIC_IP
```

### Step 2.3: Verify Installation

```bash
# Check Docker
docker --version
# Expected: Docker version 24.x.x

# Check Docker Compose
docker-compose --version
# Expected: Docker Compose version v2.x.x

# Check Nginx
nginx -v
# Expected: nginx version 1.x.x
```

## Phase 3: DNS Configuration

### Step 3.1: Configure Domain

In your domain registrar or Route 53:

```
Type: A Record
Name: @  (or your-domain.com)
Value: YOUR_ELASTIC_IP
TTL: 300

Type: A Record
Name: www
Value: YOUR_ELASTIC_IP
TTL: 300
```

### Step 3.2: Verify DNS Propagation

```bash
# Check DNS resolution
nslookup your-domain.com
# Should return your Elastic IP

# Or use dig
dig your-domain.com +short
```

Wait 5-30 minutes for DNS propagation.

## Phase 4: SSL Certificate Setup

### Step 4.1: Update Nginx Configuration

```bash
# Edit nginx.conf
nano nginx.conf

# Replace 'your-domain.com' with your actual domain in these lines:
# server_name your-domain.com www.your-domain.com;
# ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
# ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
```

### Step 4.2: Obtain SSL Certificate

```bash
# Stop Nginx if running
sudo systemctl stop nginx

# Get certificate
sudo certbot certonly --standalone \
  -d your-domain.com \
  -d www.your-domain.com \
  --non-interactive \
  --agree-tos \
  --email your-email@example.com

# Verify certificate files
sudo ls -la /etc/letsencrypt/live/your-domain.com/

# You should see:
# - fullchain.pem
# - privkey.pem
# - cert.pem
# - chain.pem
```

### Step 4.3: Configure Nginx with SSL

```bash
# Copy nginx.conf to Nginx sites
sudo cp nginx.conf /etc/nginx/conf.d/app.conf

# Test Nginx configuration
sudo nginx -t

# If successful, start Nginx
sudo systemctl start nginx
sudo systemctl enable nginx
```

## Phase 5: Docker Setup

### Step 5.1: Build Docker Image Locally (Optional Testing)

```bash
# Build image
docker build -t heroku-aws-migration .

# Run container
docker run -d \
  --name heroku-aws-app \
  -p 3000:3000 \
  -e NODE_ENV=production \
  heroku-aws-migration

# Check container status
docker ps

# Test the app
curl http://localhost:3000/health
```

### Step 5.2: Verify Nginx Proxy

```bash
# Test through Nginx
curl http://localhost/health

# Test HTTPS (after SSL setup)
curl https://your-domain.com/health
```

## Phase 6: GitHub Actions CI/CD Setup

### Step 6.1: Push Code to GitHub

```bash
git init
git add .
git commit -m "Initial commit - Heroku to AWS migration"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/demo1-heroku-aws-migration.git
git push -u origin main
```

### Step 6.2: Configure GitHub Secrets

Navigate to your repository → Settings → Secrets and variables → Actions

Add these secrets:

| Secret Name | Value | How to Get |
|-------------|-------|------------|
| `DOCKER_USERNAME` | Your Docker Hub username | Docker Hub account |
| `DOCKER_PASSWORD` | Docker Hub access token | Docker Hub → Account Settings → Security |
| `EC2_HOST` | Your Elastic IP or domain | AWS EC2 Dashboard |
| `EC2_USERNAME` | `ec2-user` or `ubuntu` | Depends on AMI |
| `EC2_SSH_KEY` | Contents of `.pem` file | The private key you downloaded |

**For EC2_SSH_KEY:**
```bash
# Copy the entire content of your .pem file
cat your-key.pem
# Copy output including -----BEGIN RSA PRIVATE KEY----- and -----END RSA PRIVATE KEY-----
```

### Step 6.3: Test GitHub Actions

```bash
# Make a small change
echo "\n# Test deployment" >> README.md
git add .
git commit -m "Test CI/CD pipeline"
git push origin main
```

Check GitHub Actions tab to see the workflow running.

## Phase 7: Verification

### Step 7.1: Health Checks

```bash
# Test health endpoint
curl https://your-domain.com/health

# Expected response:
# {"status":"healthy","uptime":xxx,"timestamp":"..."}

# Test main endpoint
curl https://your-domain.com/

# Test info endpoint
curl https://your-domain.com/api/info
```

### Step 7.2: SSL Verification

```bash
# Check SSL certificate
openssl s_client -connect your-domain.com:443 -servername your-domain.com

# Or use online tools:
# https://www.ssllabs.com/ssltest/
```

### Step 7.3: Docker Container Check

```bash
# SSH into EC2
ssh -i your-key.pem ec2-user@YOUR_ELASTIC_IP

# Check running containers
docker ps

# View logs
docker logs heroku-aws-app

# Check resource usage
docker stats heroku-aws-app --no-stream
```

## Phase 8: Monitoring Setup (Optional but Recommended)

### Step 8.1: CloudWatch Logs

```bash
# Install CloudWatch agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
sudo rpm -U ./amazon-cloudwatch-agent.rpm

# Configure agent (basic)
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -s -c default
```

### Step 8.2: Set Up Alarms

In AWS Console → CloudWatch → Alarms:
- CPU Utilization > 80%
- Network In > threshold
- Status Check failures

## Troubleshooting

### Issue: Cannot SSH into EC2

```bash
# Check security group allows SSH from your IP
# Verify you're using correct username (ec2-user vs ubuntu)
# Ensure .pem file has correct permissions (chmod 400)
```

### Issue: SSL Certificate Fails

```bash
# Verify DNS is pointing to correct IP
nslookup your-domain.com

# Check port 80 is accessible
curl http://your-domain.com

# Try standalone mode
sudo systemctl stop nginx
sudo certbot certonly --standalone -d your-domain.com
```

### Issue: Docker Container Won't Start

```bash
# Check Docker logs
docker logs heroku-aws-app

# Verify port 3000 is not in use
sudo netstat -tulpn | grep 3000

# Rebuild image
docker build --no-cache -t heroku-aws-migration .
```

### Issue: Nginx 502 Bad Gateway

```bash
# Check if app container is running
docker ps

# Check Nginx error logs
sudo tail -f /var/log/nginx/error.log

# Verify proxy_pass target
sudo nginx -t
```

### Issue: GitHub Actions Deployment Fails

```bash
# Verify all secrets are set correctly
# Check GitHub Actions logs for specific error
# Ensure EC2 security group allows SSH from GitHub Actions IPs
# Test SSH connection manually using same credentials
```

## Post-Deployment Checklist

- [ ] Application accessible via HTTPS
- [ ] Health check endpoint responding
- [ ] SSL certificate valid (A+ rating on SSL Labs)
- [ ] GitHub Actions pipeline working
- [ ] Logs are accessible
- [ ] Monitoring/alerts configured
- [ ] Backup strategy defined
- [ ] Documentation updated with actual domain

## Maintenance Tasks

### Daily
- Monitor application logs
- Check health endpoint status

### Weekly
- Review CloudWatch metrics
- Check disk space usage
- Review security group rules

### Monthly
- Update system packages
- Review and optimize costs
- Test backup/restore procedures
- SSL certificate renewal (automated with Certbot)

## Cost Optimization Tips

1. **Use Reserved Instances** for 1-year commitment (save 30-40%)
2. **Enable detailed monitoring** only if needed
3. **Use Elastic IPs** only when instance is running
4. **Set up auto-stop** for non-production instances
5. **Monitor data transfer** costs

---

**Deployment Status**: 🚀 Production Ready

**Estimated Setup Time**: 45-60 minutes

**Monthly Operating Cost**: ~$10-15 for t3.small

For questions or issues, refer to the main [README.md](README.md) or open an issue on GitHub.
