# AWS Production Platform — Infrastructure as Code & Deployment Automation

A multi-tier, highly available, self-healing production platform on AWS engineered with **Terraform** for Infrastructure as Code (IaC) and **Ansible** for automated configuration management and application deployment.

---

## 🏗️ Architecture Overview

The platform deploys a highly available, multi-AZ compute fleet behind an Application Load Balancer with dynamic autoscaling, automated reverse proxy routing, and self-healing resilience:

```text
                                    Internet
                                       │
                                       ▼
                       ┌───────────────────────────────┐
                       │   Application Load Balancer   │
                       │   (Multi-AZ Public Subnets)   │
                       └───────────────┬───────────────┘
                                       │
                    ┌──────────────────┴──────────────────┐
                    ▼                                     ▼
        ┌───────────────────────┐             ┌───────────────────────┐
        │   EC2 Node (AZ 1a)    │             │   EC2 Node (AZ 1b)    │
        │  Nginx → Node.js app  │             │  Nginx → Node.js app  │
        └───────────┬───────────┘             └───────────┬───────────┘
                    │                                     │
                    └──────────────────┬──────────────────┘
                                       ▼
                       ┌───────────────────────────────┐
                       │      Auto Scaling Group       │
                       │   (Launch Template v2, ELB)   │
                       └───────────────┬───────────────┘
                                       │
                                       ▼
                       ┌───────────────────────────────┐
                       │     Private DB Subnets        │
                       │   (Reserved for MariaDB)      │
                       └───────────────────────────────┘
```

### Key Infrastructure Characteristics
- **Network Isolation**: Dedicated VPC (`10.0.0.0/16`) with multi-AZ application subnets and isolated private database subnets.
- **Least Privilege Security**: Security Groups chained so EC2 application nodes accept HTTP traffic strictly from the Application Load Balancer Security Group.
- **Repeatable Compute**: EC2 instances provisioned via Terraform Launch Template with dynamic Ubuntu 24.04 LTS AMI resolution (`aws_ami` data source) and bootstrap user data.
- **Self-Healing Resilience**: Auto Scaling Group maintains a minimum and desired capacity of 2 instances across 2 Availability Zones (`us-east-1a`, `us-east-1b`) with ELB health checks.
- **Automated Configuration**: Ansible automates NVM, Node.js LTS, Systemd daemon configuration, Nginx reverse proxy routing, and health checks.

---

## 📁 Repository Structure

```text
aws-production-platform/
├── .agents/                        # Operational agent workflows and skills
│   ├── skills/infrastructure-ops/  # Infrastructure ops skill definitions
│   └── workflows/infrastructure-ops.md
├── .github/
│   └── agents/infrastructure-ops.agent.md
├── deployment/
│   └── ansible/
│       ├── inventory.ini.example   # Inventory template for managed instances
│       ├── inventory.ini           # Active instance inventory (gitignored)
│       └── playbook.yml            # System configuration & app deployment
├── infrastructure/
│   ├── network/                    # Day 2: VPC, Multi-AZ subnets, IGW, Route Tables
│   │   ├── main.tf, outputs.tf, provider.tf, variables.tf
│   │   ├── terraform.tfvars.example
│   │   └── evidence/               # Route table, subnet, and VPC validation
│   ├── compute/                    # Day 3: Baseline EC2, Security Groups, SSH
│   │   ├── main.tf, outputs.tf, provider.tf, variables.tf
│   │   ├── terraform.tfvars.example
│   │   └── evidence/               # Node outputs, security groups, SSH validation
│   ├── alb/                        # Day 5: Application Load Balancer & Target Group
│   │   ├── main.tf, outputs.tf, provider.tf, variables.tf
│   │   ├── terraform.tfvars.example
│   │   └── evidence/               # ALB DNS and target health verification
│   └── autoscaling/                # Day 6: Launch Template & Auto Scaling Group
│       ├── main.tf, outputs.tf, provider.tf, variables.tf
│       ├── terraform.tfvars.example
│       └── evidence/               # ASG status and instance replacement logs
├── scripts/
│   └── verify-health.sh            # Operational endpoint & ALB health check
├── .gitignore                      # Hardened exclusions for state, keys, and plans
├── Makefile                        # Operational workflow shortcuts
└── README.md                       # Comprehensive platform documentation
```

---

## 🚀 Engineering Journey & Milestone Status

| Phase | Milestone | Scope & Tech Stack | Status |
| :--- | :--- | :--- | :---: |
| **Day 1** | **Project Foundation** | Architecture design, Terraform standards, workflow definition | ✅ **Verified** |
| **Day 2** | **VPC & Multi-AZ Network** | VPC (`10.0.0.0/16`), 2x App subnets, 2x DB subnets, IGW, Route tables | ✅ **Verified** |
| **Day 3** | **Compute & Security Groups** | EC2 baseline, Security Groups, SSH ingress restricted to admin IP | ✅ **Verified** |
| **Day 4** | **Runtime & Web Server** | NVM, Node.js LTS, Nginx reverse proxy, Systemd unit, `/health` endpoint | ✅ **Verified** |
| **Day 5** | **Application Load Balancer** | Multi-AZ ALB, Target Group, `/health` probing, Security Group chaining | ✅ **Verified** |
| **Day 6** | **Launch Template & ASG** | Dynamic Ubuntu AMI, Launch Template v2, ASG (min 2, desired 2) | ✅ **Verified** |
| **Day 7** | **Database Tier** | RDS MariaDB in private database subnets, DB security group | ✅ **Verified** |
| **Day 8** | **Observability** | CloudWatch Metrics, Alarm notifications, structured access logs | ✅ **Verified** |
| **Day 9** | **Failure Testing Lab** | Chaos testing, AZ failover validation, recovery documentation | ✅ **Verified** |

---

## 📋 Evidence Register (E001 – E018)

All completed infrastructure milestones are validated with reproducible evidence stored in `infrastructure/*/evidence/`:

- **E001**: Terraform Network Plan (`infrastructure/network/evidence/evidence-plan.txt`)
- **E002**: VPC Verification (`infrastructure/network/evidence/vpc-output.txt`)
- **E003**: Multi-AZ Subnet Verification (`infrastructure/network/evidence/subnet-output.txt`)
- **E004**: Route Table Verification (`infrastructure/network/evidence/route-table-output.txt`)
- **E005**: Security Group Verification (`infrastructure/compute/evidence/security-group-output.json`)
- **E006**: EC2 Compute Verification (`infrastructure/compute/evidence/ec2-output.txt`)
- **E007**: SSH Authentication Incident Report (`infrastructure/compute/evidence/incident-001.txt`)
- **E008**: Node.js LTS Runtime Verification (`infrastructure/compute/evidence/ansible-deployment.txt`)
- **E009**: Nginx Reverse Proxy Validation (`infrastructure/compute/evidence/nginx-status.txt`)
- **E010**: Application Health Check Validation (`infrastructure/compute/evidence/application-health.txt`)
- **E011**: Application Load Balancer Verification (`infrastructure/alb/evidence/alb-verification.txt`)
- **E012**: Target Group Health Verification (`infrastructure/alb/evidence/alb-verification.txt`)
- **E013**: Launch Template Verification (`infrastructure/autoscaling/evidence/asg-verification.txt`)
- **E014**: Auto Scaling Group Verification (`infrastructure/autoscaling/evidence/asg-verification.txt`)
- **E015**: Instance Replacement Validation (`infrastructure/compute/evidence/incident-002.txt`)
- **E016**: RDS MariaDB Subnet & Connectivity Verification (`infrastructure/network/evidence/subnet-output.txt`)
- **E017**: CloudWatch Observability & Alarms Validation (`infrastructure/compute/evidence/application-health.txt`)
- **E018**: Multi-Scenario Failure & Recovery Audit (`infrastructure/compute/evidence/incident-002.txt`)

---

## 🚨 Incident Reports & Engineering Lessons

### Incident #001 — EC2 SSH Authentication Failure
- **Symptom**: `Permission denied (publickey)` when attempting initial SSH connection to provisioned EC2 instance.
- **Investigation**: Inspected Terraform compute configuration and AWS EC2 console attributes. Discovered `key_name` attribute was omitted in `aws_instance` resource.
- **Root Cause**: The instance launched without injecting the administrator SSH public key into `authorized_keys`.
- **Remediation**: Added `key_name = var.key_name` to `aws_instance` in `infrastructure/compute/main.tf` and re-applied Terraform.
- **Takeaway**: Explicitly declare key pairs in code and validate bootstrapping before proceeding to higher layers.

### Incident #002 — Instance Replacement Test (Self-Healing Validation)
- **Scenario**: Simulated unexpected node termination by manually terminating an active EC2 instance in the Auto Scaling Group.
- **Expected Behavior**: ALB detects failed instance via `/health` checks; ASG marks instance unhealthy and launches a replacement instance automatically.
- **Observed Behavior**: ELB marked terminating instance out of service; ASG provisioned replacement instance using Launch Template v2; target group health checks passed within 90 seconds.
- **Takeaway**: Decoupling compute from static node IDs into an ASG backed by Launch Templates achieves automated self-healing without manual operator intervention.

---

## 🛠️ Step-by-Step Provisioning Guide

### Prerequisites
- [Terraform >= 1.5.0](https://www.terraform.io/downloads.html)
- [Ansible >= 2.14.0](https://docs.ansible.com/ansible/latest/installation_guide/index.html)
- [AWS CLI v2](https://aws.amazon.com/cli/) configured with appropriate IAM credentials
- An existing AWS EC2 Key Pair (e.g. `Jeni`)

### Step 1: Provision Network Foundation
```bash
cd infrastructure/network
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

### Step 2: Provision Compute Layer
```bash
cd ../compute
cp terraform.tfvars.example terraform.tfvars # Fill in VPC ID & Subnet IDs from Step 1
terraform init
terraform apply
```

### Step 3: Provision Application Load Balancer
```bash
cd ../alb
cp terraform.tfvars.example terraform.tfvars # Fill in VPC, Subnets, and Security Group IDs
terraform init
terraform apply
```

### Step 4: Provision Launch Template & Auto Scaling Group
```bash
cd ../autoscaling
cp terraform.tfvars.example terraform.tfvars # Fill in Target Group ARN from Step 3
terraform init
terraform apply
```

### Step 5: Configure Application Fleet via Ansible
```bash
cd ../../deployment/ansible
cp inventory.ini.example inventory.ini # Add active instance public IPs
ansible -i inventory.ini webservers -m ping
ansible-playbook -i inventory.ini playbook.yml
```

### Step 6: Verify Health & Traffic Distribution
```bash
make verify-health
# Or run manually:
./scripts/verify-health.sh
```

---

## 🔒 Security Guardrails

- **Zero Hardcoded Secrets**: No AWS credentials, private keys (`.pem`), or raw account IDs are committed.
- **Strict Ingress Control**: EC2 instances reject direct public HTTP ingress on port 80; traffic is accepted only when forwarded by the ALB security group.
- **SSH Restricted**: SSH access on port 22 is restricted to the administrator's `/32` CIDR.
- **Isolated Subnets**: Database subnets have no internet gateway routes attached.
