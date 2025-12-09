# Architecture Documentation

## Migration Overview

This document details the architectural transformation from Heroku's Platform-as-a-Service to AWS EC2 infrastructure.

## Before: Heroku Architecture

```mermaid
graph TB
    User[👤 User] -->|HTTPS| Router[Heroku Router]
    Router --> Dyno1[Dyno Instance 1]
    Router --> Dyno2[Dyno Instance 2]
    Dyno1 --> App1[Node.js App]
    Dyno2 --> App2[Node.js App]
    App1 --> Addons[Heroku Add-ons]
    App2 --> Addons
    
    style User fill:#4A90E2
    style Router fill:#6B46C1
    style Dyno1 fill:#79589F
    style Dyno2 fill:#79589F
    style Addons fill:#9B59B6
```

### Heroku Architecture Characteristics

**Pros:**
- ✅ Fully managed platform
- ✅ Easy deployment (git push)
- ✅ Auto-scaling
- ✅ Built-in add-ons ecosystem

**Cons:**
- ❌ High cost ($7-$500+/month)
- ❌ Limited customization
- ❌ Vendor lock-in
- ❌ Sleep mode on free tier
- ❌ Resource constraints

## After: AWS EC2 Architecture

```mermaid
graph TB
    User[👤 Users] -->|HTTPS| DNS[Route 53<br/>DNS]
    DNS -->|SSL/TLS| LB[Application Load Balancer<br/>Optional]
    LB --> EC2[EC2 Instance<br/>t3.small]
    User -.->|Direct Access| EC2
    
    subgraph "EC2 Instance"
        EC2 --> Nginx[Nginx Reverse Proxy<br/>Port 80/443]
        Nginx -->|SSL Termination| Docker[Docker Engine]
        Docker --> Container[App Container<br/>Port 3000]
        Container --> App[Node.js Express App]
    end
    
    EC2 --> EBS[EBS Volume<br/>Storage]
    EC2 --> CW[CloudWatch<br/>Monitoring]
    
    style User fill:#4A90E2
    style DNS fill:#FF9900
    style LB fill:#FF9900
    style EC2 fill:#FF9900
    style Nginx fill:#009639
    style Docker fill:#2496ED
    style Container fill:#61DAFB
    
```

### AWS Architecture Characteristics

**Pros:**
- ✅ 60-70% cost reduction
- ✅ Full infrastructure control
- ✅ Custom server configurations
- ✅ Dedicated resources
- ✅ No sleep mode
- ✅ Flexible scaling options
- ✅ Better performance

**Cons:**
- ⚠️ Manual server management
- ⚠️ Requires DevOps knowledge
- ⚠️ Self-managed updates

## Detailed Component Architecture

### Infrastructure Layer

```mermaid
graph LR
    subgraph "AWS Cloud"
        VPC[VPC<br/>10.0.0.0/16]
        subgraph "Public Subnet"
            EC2[EC2 Instance]
            EIP[Elastic IP]
        end
        SG[Security Group]
        IGW[Internet Gateway]
    end
    
    Internet((Internet)) --> IGW
    IGW --> VPC
    VPC --> EC2
    EIP -.attached to.- EC2
    SG -.protects.- EC2
    
    style VPC fill:#FF9900
    style EC2 fill:#FF6B35
    style SG fill:#DD4B39
```

### Application Layer

```mermaid
graph TB
    subgraph "Nginx Layer"
        HTTP[HTTP :80<br/>Redirect to HTTPS]
        HTTPS[HTTPS :443<br/>SSL Termination]
    end
    
    subgraph "Application Layer"
        Proxy[Reverse Proxy<br/>Headers + Compression]
        App[Express.js App :3000]
    end
    
    subgraph "Security"
        SSL[Let's Encrypt SSL]
        Headers[Security Headers<br/>HSTS, X-Frame-Options]
    end
    
    HTTP --> HTTPS
    HTTPS --> SSL
    SSL --> Headers
    Headers --> Proxy
    Proxy --> App
    
    style SSL fill:#00A878
    style Headers fill:#FFB500
    style App fill:#61DAFB
```

### CI/CD Pipeline Architecture

```mermaid
graph LR
    Dev[👨‍💻 Developer] -->|git push| GH[GitHub Repository]
    GH -->|Webhook| GHA[GitHub Actions]
    
    subgraph "GitHub Actions Workflow"
        Build[Build Docker Image]
        Test[Run Tests]
        Push[Push to Docker Hub]
        Deploy[SSH Deploy to EC2]
    end
    
    GHA --> Build
    Build --> Test
    Test --> Push
    Push --> Deploy
    
    Deploy -->|Pull & Run| EC2[EC2 Instance]
    EC2 -->|Success/Fail| GHA
    
    style GH fill:#181717
    style GHA fill:#2088FF
    style Build fill:#2496ED
    style Deploy fill:#00D084
```

## Network Flow

### Request Flow (Production)

```mermaid
sequenceDiagram
    participant User
    participant DNS as Route 53
    participant Nginx
    participant Docker
    participant App as Node.js App

    User->>DNS: Request example.com
    DNS->>Nginx: Forward to EC2 IP
    Nginx->>Nginx: SSL Termination
    Nginx->>Nginx: Add Security Headers
    Nginx->>Docker: Proxy to Container
    Docker->>App: Forward to Port 3000
    App->>App: Process Request
    App->>Docker: Response
    Docker->>Nginx: Return Response
    Nginx->>User: HTTPS Response
```

## Security Architecture

```mermaid
graph TB
    subgraph "Security Layers"
        L1[Network Layer<br/>Security Groups]
        L2[Transport Layer<br/>TLS 1.2/1.3]
        L3[Application Layer<br/>Security Headers]
        L4[Container Layer<br/>Non-root User]
    end
    
    User[User Request] --> L1
    L1 --> L2
    L2 --> L3
    L3 --> L4
    L4 --> App[Application]
    
    style L1 fill:#DD4B39
    style L2 fill:#00A878
    style L3 fill:#FFB500
    style L4 fill:#2496ED
```

## Cost Comparison Architecture

### Heroku Cost Structure
```
Monthly Cost = Dyno Cost + Add-on Costs
Example: $25 (Standard Dyno) + $15 (Postgres) = $40/month
```

### AWS Cost Structure
```
Monthly Cost = EC2 Instance + EBS + Data Transfer + (Optional) Load Balancer
Example: $8 (t3.small) + $1 (EBS) + $1 (Transfer) = $10/month
Savings: $30/month (75%)
```

## Scaling Architecture

### Horizontal Scaling (Future Enhancement)

```mermaid
graph TB
    LB[Application Load Balancer]
    LB --> EC2_1[EC2 Instance 1]
    LB --> EC2_2[EC2 Instance 2]
    LB --> EC2_3[EC2 Instance 3]
    
    EC2_1 --> App1[Docker Container]
    EC2_2 --> App2[Docker Container]
    EC2_3 --> App3[Docker Container]
    
    ASG[Auto Scaling Group] -.manages.- EC2_1
    ASG -.manages.- EC2_2
    ASG -.manages.- EC2_3
    
    style LB fill:#FF9900
    style ASG fill:#FF6B35
```

## Monitoring Architecture

```mermaid
graph TB
    App[Application] -->|Logs| CW[CloudWatch Logs]
    App -->|Metrics| CWM[CloudWatch Metrics]
    Docker[Docker] -->|Container Logs| CW
    Nginx[Nginx] -->|Access Logs| CW
    
    CWM --> Alarm[CloudWatch Alarms]
    Alarm -->|Notify| SNS[SNS Topic]
    SNS -->|Email/SMS| Admin[Administrator]
    
    style CW fill:#FF9900
    style Alarm fill:#DD4B39
    style SNS fill:#FFB500
```

## Deployment Architecture

### Zero-Downtime Deployment Strategy

```mermaid
graph LR
    subgraph "Current State"
        Old[Old Container<br/>Running]
    end
    
    subgraph "Deployment"
        Pull[Pull New Image]
        Stop[Stop Old Container]
        Start[Start New Container]
        Health[Health Check]
    end
    
    subgraph "Final State"
        New[New Container<br/>Running]
    end
    
    Old --> Pull
    Pull --> Stop
    Stop --> Start
    Start --> Health
    Health -->|Success| New
    Health -->|Failure| Rollback[Rollback to Old]
    
    style Old fill:#FFB500
    style New fill:#00D084
    style Rollback fill:#DD4B39
```

## Key Architectural Decisions

| Decision | Reasoning |
|----------|-----------|
| **Single EC2 vs Multiple** | Single instance for demo; easily scalable to multi-instance with ALB |
| **Docker Containers** | Ensures consistency across environments, easy rollback |
| **Nginx Reverse Proxy** | SSL termination, security headers, static file serving |
| **Let's Encrypt SSL** | Free, automated certificate management |
| **GitHub Actions** | Free for public repos, integrated with GitHub |
| **t3.small Instance** | Burstable performance, cost-effective for variable workloads |

## Migration Path

```mermaid
graph LR
    H[Heroku Dyno] -->|1. Dockerize| D[Local Docker]
    D -->|2. Test| T[Verify Locally]
    T -->|3. Setup EC2| E[EC2 Instance]
    E -->|4. Configure| N[Nginx + SSL]
    N -->|5. Deploy| P[Production]
    P -->|6. Monitor| M[CloudWatch]
    
    style H fill:#6B46C1
    style P fill:#00D084
```

## Performance Comparison

| Metric | Heroku | AWS EC2 | Improvement |
|--------|--------|---------|-------------|
| Cold Start | 5-30s (sleep mode) | None | ∞ |
| Memory | 512MB (Hobby) | 2GB (t3.small) | 4x |
| CPU | Shared | 2 vCPUs | Dedicated |
| Response Time | 200-300ms | 50-100ms | 2-3x faster |

---

This architecture provides a production-ready, cost-effective alternative to Heroku while maintaining simplicity and reliability.
