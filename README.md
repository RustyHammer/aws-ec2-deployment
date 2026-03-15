# Deploiement AWS EC2

Scripts et documentation pour deployer une application conteneurisee sur AWS EC2.

> Projet realise dans le cadre du [DevOps Bootcamp TechWorld with Nana](https://www.techworld-with-nana.com/) (2025).
> L'implementation, la documentation et les ameliorations sont mon travail personnel.

---

## Architecture

```mermaid
graph TB
    subgraph "Poste Developpeur / Jenkins"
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

## Structure du projet

```
.
├── scripts/
│   ├── setup-ec2.sh            # Initialisation de l'instance EC2
│   └── deploy.sh               # Script de deploiement
├── docker-compose.prod.yaml    # Compose de production
├── docs/
│   └── architecture.md         # Details de l'infrastructure AWS
└── README.md
```

## Guide etape par etape

### 1. Creer l'instance EC2

- **AMI** : Amazon Linux 2 (ou Ubuntu 22.04)
- **Type** : `t2.micro` (free tier) ou `t2.small` pour une app reelle
- **Key Pair** : Creer ou selectionner une paire de cles SSH
- **Storage** : 8 Go minimum (20 Go recommande pour Docker)

### 2. Configurer le Security Group

| Rule | Type | Port | Source | Raison |
|------|------|------|--------|--------|
| SSH | TCP | 22 | Votre IP | Administration |
| HTTP | TCP | 8080 | 0.0.0.0/0 | Acces a l'application |
| PostgreSQL | TCP | 5432 | sg-self | Interne uniquement |

**Decisions techniques :**
- Le port SSH est restreint a votre IP (pas `0.0.0.0/0`) pour limiter la surface d'attaque
- PostgreSQL n'est accessible que depuis les autres containers du meme security group
- En production, on ajouterait un Load Balancer devant le port 80/443

### 3. Initialiser l'instance

```bash
ssh -i my-key.pem ec2-user@<EC2_PUBLIC_IP>
# Puis executer le script d'initialisation :
bash setup-ec2.sh
```

### 4. Deployer l'application

```bash
# Depuis la machine locale ou Jenkins :
scp docker-compose.prod.yaml ec2-user@<EC2_PUBLIC_IP>:/home/ec2-user/
scp scripts/deploy.sh ec2-user@<EC2_PUBLIC_IP>:/home/ec2-user/
ssh ec2-user@<EC2_PUBLIC_IP> "bash deploy.sh my-app:1.0.0"
```

## Estimation des couts (region eu-central-1)

| Ressource | Type | Cout mensuel estime |
|-----------|------|---------------------|
| EC2 | t2.micro (free tier) | 0 EUR (1ere annee) |
| EC2 | t2.small | ~17 EUR |
| EBS | 20 Go gp3 | ~1.80 EUR |
| Data Transfer | 10 Go sortant | ~0.90 EUR |
| **Total** | | **~20 EUR/mois** |

## Ce que j'ai appris

- Creer et configurer une instance EC2 depuis la console AWS
- Configurer les Security Groups selon le principe du moindre privilege
- Se connecter via SSH avec une key pair
- Installer Docker sur Amazon Linux 2
- Deployer des containers Docker via SSH depuis Jenkins
- Gerer les variables d'environnement pour les secrets en production

## Ce que je changerais en production

- Utiliser **Terraform** pour provisionner l'infra (Infrastructure as Code)
- Remplacer EC2 par **ECS** ou **EKS** pour l'orchestration
- Ajouter un **Application Load Balancer** avec HTTPS (certificat ACM)
- Mettre l'instance dans un **private subnet** avec un NAT Gateway
- Utiliser **AWS Secrets Manager** au lieu de variables d'environnement
- Configurer **CloudWatch** pour le monitoring et les alertes
