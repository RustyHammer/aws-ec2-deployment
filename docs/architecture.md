# Architecture AWS detaillee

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

## Security Group - Regles detaillees

### Inbound

| Priorite | Protocole | Port | Source | Description |
|----------|-----------|------|--------|-------------|
| 1 | TCP | 22 | Mon IP/32 | SSH - restreint a mon IP |
| 2 | TCP | 8080 | 0.0.0.0/0 | Application web |

### Outbound

| Protocole | Port | Destination | Description |
|-----------|------|-------------|-------------|
| All | All | 0.0.0.0/0 | Sortie vers Internet (Docker pull, yum update) |

## Choix techniques

### Pourquoi Amazon Linux 2 ?
- Optimise pour AWS (meilleure integration avec les services AWS)
- Leger et rapide au demarrage
- Support long terme par Amazon
- `yum` package manager, familier pour les utilisateurs CentOS/RHEL

### Pourquoi t2.micro ?
- Eligible au Free Tier AWS (750h/mois pendant 12 mois)
- Suffisant pour une app de demo (1 vCPU, 1 Go RAM)
- Pour une vraie app, upgrader vers t3.small ou t3.medium

### Pourquoi pas un private subnet ?
- En apprentissage, un public subnet simplifie l'acces SSH et le debugging
- En production, l'instance devrait etre dans un private subnet avec :
  - Un bastion host ou AWS Systems Manager pour l'acces SSH
  - Un NAT Gateway pour la sortie Internet
  - Un Application Load Balancer dans le public subnet
