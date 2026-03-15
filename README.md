# AWS EC2 Deployment

Scripts and documentation for deploying a containerized application on AWS EC2.

> Project built as a hands-on exercise during the [DevOps Bootcamp by TechWorld with Nana](https://www.techworld-with-nana.com/) (2025).
> Implementation, documentation and improvements are my own work.

---

## Architecture

```mermaid
graph TB
    subgraph "Developer Workstation / Jenkins"
        DEV[CI/CD Pipeline]
    end

    subgraph "AWS Cloud"
        subgraph "VPC"
            subgraph "Public Subnet"
                EC2[EC2 Instance<br/>Amazon Linux 2]
            end
            SG[Security Group]
        end
    end

    subgraph "Docker Hub"
        DH[Registry]
    end

    DEV -->|1. SSH + SCP| EC2
    DEV -->|2. docker push| DH
    EC2 -->|3. docker pull| DH
    SG -->|Port 22 SSH| EC2
    SG -->|Port 8080 App| EC2
```

## Project Structure

```
.
├── scripts/
│   ├── setup-ec2.sh            # EC2 instance initialization
│   └── deploy.sh               # Deployment script
├── docker-compose.prod.yaml    # Production Compose file
├── docs/
│   └── architecture.md         # AWS infrastructure details
└── README.md
```

## Step-by-Step Guide

### 1. Create the EC2 Instance

- **AMI**: Amazon Linux 2 (or Ubuntu 22.04)
- **Type**: `t2.micro` (free tier) or `t2.small` for a real app
- **Key Pair**: Create or select an SSH key pair
- **Storage**: 8 GB minimum (20 GB recommended for Docker)

### 2. Configure the Security Group

| Rule | Type | Port | Source | Reason |
|------|------|------|--------|--------|
| SSH | TCP | 22 | Your IP | Administration |
| HTTP | TCP | 8080 | 0.0.0.0/0 | Application access |
| PostgreSQL | TCP | 5432 | sg-self | Internal only |

**Technical Decisions:**
- SSH port is restricted to your IP (not `0.0.0.0/0`) to minimize attack surface
- PostgreSQL is only accessible from other containers in the same security group
- In production, you'd add a Load Balancer in front of port 80/443

### 3. Initialize the Instance

```bash
ssh -i my-key.pem ec2-user@<EC2_PUBLIC_IP>
# Then run the initialization script:
bash setup-ec2.sh
```

### 4. Deploy the Application

```bash
# From local machine or Jenkins:
scp docker-compose.prod.yaml ec2-user@<EC2_PUBLIC_IP>:/home/ec2-user/
scp scripts/deploy.sh ec2-user@<EC2_PUBLIC_IP>:/home/ec2-user/
ssh ec2-user@<EC2_PUBLIC_IP> "bash deploy.sh my-app:1.0.0"
```

## Cost Estimate (eu-central-1 region)

| Resource | Type | Estimated Monthly Cost |
|----------|------|------------------------|
| EC2 | t2.micro (free tier) | $0 (first year) |
| EC2 | t2.small | ~$19 |
| EBS | 20 GB gp3 | ~$2 |
| Data Transfer | 10 GB outbound | ~$1 |
| **Total** | | **~$22/month** |

## What I Learned

- Creating and configuring an EC2 instance from the AWS console
- Configuring Security Groups following the principle of least privilege
- Connecting via SSH with a key pair
- Installing Docker on Amazon Linux 2
- Deploying Docker containers via SSH from Jenkins
- Managing environment variables for secrets in production

## What I Would Change in Production

- Use **Terraform** to provision infrastructure (Infrastructure as Code)
- Replace EC2 with **ECS** or **EKS** for orchestration
- Add an **Application Load Balancer** with HTTPS (ACM certificate)
- Place the instance in a **private subnet** with a NAT Gateway
- Use **AWS Secrets Manager** instead of environment variables
- Set up **CloudWatch** for monitoring and alerting
