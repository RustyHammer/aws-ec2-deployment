# Detailed AWS Architecture

## Infrastructure

```mermaid
graph TB
    subgraph "AWS Region eu-central-1"
        subgraph "VPC 10.0.0.0/16"
            subgraph "Public Subnet 10.0.1.0/24"
                EC2["EC2 t2.micro<br/>Amazon Linux 2<br/>Docker + Docker Compose"]
            end
            IGW[Internet Gateway]
            SG[Security Group]
        end
    end

    INTERNET[Internet] --> IGW
    IGW --> EC2
    SG --> EC2
```

## Security Group - Detailed Rules

### Inbound

| Priority | Protocol | Port | Source | Description |
|----------|----------|------|--------|-------------|
| 1 | TCP | 22 | My IP/32 | SSH - restricted to my IP |
| 2 | TCP | 8080 | 0.0.0.0/0 | Web application |

### Outbound

| Protocol | Port | Destination | Description |
|----------|------|-------------|-------------|
| All | All | 0.0.0.0/0 | Outbound to Internet (Docker pull, yum update) |

## Technical Decisions

### Why Amazon Linux 2?
- Optimized for AWS (better integration with AWS services)
- Lightweight and fast to boot
- Long-term support by Amazon
- `yum` package manager, familiar to CentOS/RHEL users

### Why t2.micro?
- Eligible for AWS Free Tier (750h/month for 12 months)
- Sufficient for a demo app (1 vCPU, 1 GB RAM)
- For a real app, upgrade to t3.small or t3.medium

### Why not a private subnet?
- For learning purposes, a public subnet simplifies SSH access and debugging
- In production, the instance should be in a private subnet with:
  - A bastion host or AWS Systems Manager for SSH access
  - A NAT Gateway for outbound Internet access
  - An Application Load Balancer in the public subnet
