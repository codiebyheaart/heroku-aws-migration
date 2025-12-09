# Cost Analysis: Heroku vs AWS EC2

A detailed comparison of costs when running a web application on Heroku versus AWS EC2.

## Executive Summary

**Bottom Line**: Migrating from Heroku to AWS EC2 can save **60-75% on monthly costs** depending on your tier and usage.

| Metric | Heroku | AWS EC2 | Savings |
|--------|--------|---------|---------|
| **Basic Tier** | $7/month | $2.50/month | 64% |
| **Standard Tier** | $25-50/month | $8-15/month | 68-70% |
| **Production Tier** | $250-500/month | $50-150/month | 70-80% |

## Detailed Cost Breakdown

### Scenario 1: Hobby/Small Project

#### Heroku Costs
```
Hobby Dyno                    $7.00/month
Heroku Postgres (Mini)       $5.00/month
Heroku Redis (Mini)          $3.00/month
SSL Certificate               FREE (included)
--------------------------------
TOTAL:                       $15.00/month
```

#### AWS EC2 Costs
```
t3.micro EC2 Instance        $7.50/month  (on-demand)
  or t3.micro Reserved       $5.00/month  (1-year)
EBS Storage (8 GB)           $0.80/month
Data Transfer Out (1 GB)     $0.09/month
Elastic IP                    FREE (while attached)
SSL Certificate (Let's Encrypt) FREE
--------------------------------
TOTAL (On-Demand):           $8.39/month
TOTAL (Reserved):            $5.89/month

SAVINGS: $6.61/month (44%) or $9.11/month (61%)
```

### Scenario 2: Standard Production Application

#### Heroku Costs
```
Standard 1X Dyno (x2)        $50.00/month
Heroku Postgres (Standard 0) $50.00/month
Heroku Redis (Premium 0)     $15.00/month
Heroku Scheduler             $0.00
SSL Certificate               FREE
Advanced Monitoring          $10.00/month (optional)
--------------------------------
TOTAL:                       $125.00/month
```

#### AWS EC2 Costs
```
t3.small EC2 Instance        $15.20/month (on-demand)
  or t3.small Reserved       $10.00/month (1-year)
EBS Storage (20 GB)          $2.00/month
Data Transfer Out (10 GB)    $0.90/month
Application Load Balancer    $16.20/month (optional)
Route 53 Hosted Zone         $0.50/month
CloudWatch Logs              $3.00/month
RDS t3.micro (for database)  $12.50/month
ElastiCache (optional)       $12.00/month
--------------------------------
TOTAL (On-Demand w/ DB):     $46.10/month
TOTAL (Reserved w/ DB):      $40.90/month

With Load Balancer:          $62.30/month (on-demand)

SAVINGS: $78.90/month (63%) to $84.10/month (67%)
```

### Scenario 3: High-Traffic Production

#### Heroku Costs
```
Performance-M Dyno (x4)      $1,000.00/month
Heroku Postgres (Standard 4) $200.00/month
Heroku Redis (Premium 3)     $60.00/month
Heroku Shield (Compliance)   $3,000.00/month (if needed)
--------------------------------
TOTAL:                       $1,260.00/month
With Shield:                 $4,260.00/month
```

#### AWS EC2 Costs
```
t3.medium EC2 (x2)           $60.96/month (on-demand)
  or Reserved                $40.00/month each
Application Load Balancer    $16.20/month
RDS db.t3.small (Multi-AZ)   $50.00/month
ElastiCache r6g.large        $80.00/month
EBS Storage (50 GB x2)       $10.00/month
Data Transfer (50 GB)        $4.50/month
Route 53                     $0.50/month
CloudWatch                   $10.00/month
Auto Scaling                  FREE
--------------------------------
TOTAL (On-Demand):           $232.16/month
TOTAL (Reserved):            $211.20/month

SAVINGS: $1,027.84/month (82%) to $1,048.80/month (83%)
```

## Cost Comparison Chart

### Monthly Costs by Tier

```mermaid
graph TB
    subgraph "Monthly Costs Comparison"
        H1[Heroku Hobby: $15]
        A1[AWS Basic: $6-9]
        
        H2[Heroku Standard: $125]
        A2[AWS Standard: $41-62]
        
        H3[Heroku Production: $1,260]
        A3[AWS Production: $211-232]
    end
    
    style H1 fill:#6B46C1
    style H2 fill:#6B46C1
    style H3 fill:#6B46C1
    style A1 fill:#00D084
    style A2 fill:#00D084
    style A3 fill:#00D084
```

### Annual Cost Projection

| Tier | Heroku/Year | AWS/Year | Annual Savings |
|------|-------------|----------|----------------|
| Basic | $180 | $71-101 | $79-109 |
| Standard | $1,500 | $492-748 | $752-1,008 |
| Production | $15,120 | $2,534-2,786 | $12,334-12,586|

## Additional Cost Factors

### Hidden Costs to Consider

#### Heroku Hidden Costs
- ❌ Limited free tier (apps sleep after 30 mins)
- ❌ Add-on costs stack quickly
- ❌ Premium features often required for production
- ❌ Scaling costs increase linearly
- ❌ No reserved pricing options

#### AWS Costs to Monitor
- ⚠️ Data transfer out (beyond free tier: $0.09/GB)
- ⚠️ EBS snapshots ($0.05/GB-month)
- ⚠️ Elastic IP when not attached ($0.005/hour = $3.60/month)
- ⚠️ Load Balancer if needed ($16.20 + $0.008/LCU-hour)
- ⚠️ CloudWatch detailed monitoring ($7/instance/month)

### AWS Cost Optimizations

1. **Reserved Instances** (1-year commitment)
   - Savings: 30-40% vs on-demand
   - Best for: Predictable workloads

2. **Savings Plans** (1 or 3-year commitment)
   - Savings: Up to 72%
   - More flexible than Reserved Instances

3. **Spot Instances** (for non-critical workloads)
   - Savings: Up to 90%
   - Can be interrupted

4. **Right-Sizing**
   - Start with t3.micro, scale as needed
   - Use burstable instances for variable load

5. **Auto Scaling**
   - Scale down during off-peak hours
   - Can save 30-50% on compute costs

## Real-World Example

### Case Study: E-commerce Application

**Before (Heroku)**
```
Web Dynos: 4 x Standard-2X    $200/month
Worker Dynos: 2 x Standard-1X  $50/month
Postgres: Standard-2           $100/month
Redis: Premium-1               $30/month
Papertrail Logging             $7/month
New Relic Monitoring           $99/month
File Storage (S3 via add-on)   $25/month
────────────────────────────────────────
TOTAL:                         $511/month
Annual Cost:                   $6,132
```

**After (AWS)**
```
EC2: 2x t3.medium (Reserved)   $60/month
RDS: db.t3.small              $25/month
ElastiCache: cache.t3.micro    $12/month
ALB: Application Load Balancer $16.20/month
S3: Storage                    $3/month
CloudWatch: Logging + Metrics  $10/month
Route 53: DNS                  $0.50/month
────────────────────────────────────────
TOTAL:                         $126.70/month
Annual Cost:                   $1,520

ANNUAL SAVINGS:                $4,612 (75%)
```

## 3-Year Cost Projection

```mermaid
graph LR
    subgraph "Standard Tier - 3 Year Total"
        H[Heroku: $4,500]
        A[AWS: $1,476-$2,244]
        S[Savings: $2,256-$3,024]
    end
    
    style H fill:#DD4B39
    style A fill:#00D084
    style S fill:#FFB500
```

## AWS Pricing Calculator Examples

### Example 1: Simple Web App

**AWS Monthly Estimate**: $8.39
- Region: US East (N. Virginia)
- EC2: t3.micro (730 hours/month)
- EBS: 8 GB General Purpose SSD
- Data Transfer: 1 GB outbound

[View in AWS Calculator →](https://calculator.aws)

### Example 2: Production App with Database

**AWS Monthly Estimate**: $46.10
- Region: US East (N. Virginia)  
- EC2: t3.small (730 hours/month)
- RDS: db.t3.micro PostgreSQL (730 hours)
- EBS: 20 GB storage across instances
- Data Transfer: 10 GB outbound

### Example 3: High-Availability Setup

**AWS Monthly Estimate**: $232.16
- Region: US East (N. Virginia)
- EC2: 2x t3.medium (Multi-AZ)
- ALB: Application Load Balancer
- RDS: db.t3.small Multi-AZ
- ElastiCache: cache.r6g.large
- Data Transfer: 50 GB outbound

## Break-Even Analysis

### Time to Recoup Migration Effort

Assuming migration takes 40 hours at $100/hour consulting rate:

| Tier | Initial Cost | Monthly Savings | Break-Even Time |
|------|--------------|-----------------|-----------------|
| Basic | $4,000 | $9.11 | 14.6 months |
| Standard | $4,000 | $84.10 | 1.6 months |
| Production | $4,000 | $1,048.80 | 1.3 months |

**Conclusion**: For standard and production workloads, migration pays for itself in less than 2 months.

## TCO (Total Cost of Ownership) Considerations

### Hidden Time Costs

**Heroku Benefits**:
- ✅ Zero infrastructure management
- ✅ Instant deployments
- ✅ Managed databases
- ✅ One-click add-ons

**AWS Responsibilities**:
- ⚠️ Server updates (~2 hours/month)
- ⚠️ Security patches (~1 hour/month)
- ⚠️ Backup management (~1 hour/month)
- ⚠️ Scaling adjustments (~1 hour/month)

**Total Monthly Time**: ~5 hours/month at $100/hour = $500/month equivalent cost

**However**, this is offset by:
- Automated deployment (GitHub Actions)
- Automated SSL renewal
- Auto-scaling capabilities (when configured)
- Long-term learning and control

## Recommendations

### When to Stay on Heroku
- 👍 Rapid prototyping/MVP
- 👍 No DevOps resources
- 👍 Time-to-market is critical
- 👍 Small team (<5 people)
- 👍 Budget isn't primary concern

### When to Migrate to AWS
- 👍 Cost optimization priority
- 👍 Need infrastructure control
- 👍 Team has DevOps skills
- 👍 Moderate to high traffic
- 👍 Long-term project (>6 months)
- 👍 Scaling requirements
- 👍 Custom server configurations needed

## Summary

| Factor | Winner | Margin |
|--------|--------|--------|
| **Cost** | AWS | 60-75% cheaper |
| **Ease of Use** | Heroku | Much simpler |
| **Control** | AWS | Full control |
| **Scalability** | AWS | More flexible |
| **Setup Time** | Heroku | Minutes vs hours |
| **Maintenance** | Heroku | Fully managed |
| **Performance** | AWS | Dedicated resources |

### Final Cost Comparison

**For a standard production application:**
- **Heroku**: $125/month = $1,500/year
- **AWS**: $46/month = $552/year  
- **Savings**: $948/year (63%)

**Over 3 years**: **$2,844 in savings**

---

*All prices are estimates based on US East region and standard pricing as of December 2025. Actual costs may vary based on usage patterns and specific requirements.*

*For the most up-to-date pricing, use the [AWS Pricing Calculator](https://calculator.aws) and [Heroku Pricing](https://www.heroku.com/pricing).*
