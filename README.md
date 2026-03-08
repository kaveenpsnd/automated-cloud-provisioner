# ACIP | Automated Cloud Infrastructure Pipeline

An end-to-end DevOps pipeline that **provisions** cloud infrastructure on AWS with Terraform, **configures** it with Ansible, and **deploys** a Prometheus + Grafana monitoring stack using Docker Compose.

## Architecture

```
┌──────────────┐       ┌──────────────┐       ┌──────────────────────────┐
│  Terraform   │──────▶│   Ansible    │──────▶│   AWS EC2 Instance       │
│  Provision   │       │  Configure   │       │  ┌────────────────────┐  │
│  EC2 + SG    │       │  Docker +    │       │  │  Docker Compose    │  │
│  + Key Pair  │       │  Deploy      │       │  │  ┌──────────────┐  │  │
└──────────────┘       └──────────────┘       │  │  │ Prometheus   │  │  │
                                              │  │  │ :9090        │  │  │
                                              │  │  ├──────────────┤  │  │
                                              │  │  │ Grafana      │  │  │
                                              │  │  │ :3000        │  │  │
                                              │  │  └──────────────┘  │  │
                                              │  └────────────────────┘  │
                                              └──────────────────────────┘
```

## Tech Stack

| Tool             | Purpose                                      |
|------------------|----------------------------------------------|
| **Terraform**    | Infrastructure as Code — provisions AWS resources |
| **Ansible**      | Configuration management — installs Docker & deploys containers |
| **Docker Compose** | Container orchestration — runs Prometheus & Grafana |
| **Prometheus**   | Metrics collection and monitoring             |
| **Grafana**      | Metrics visualization and dashboards          |
| **AWS EC2**      | Cloud compute (t3.micro, Ubuntu)              |

## Project Structure

```
├── main.tf              # Terraform config — EC2 instance, security group, key pair
├── inventory.ini        # Ansible inventory — target host details
├── playbook.yml         # Ansible playbook — server setup & app deployment
├── docker-compose.yml   # Docker Compose — Prometheus + Grafana services
├── prometheus.yml       # Prometheus scrape configuration
├── devops-key           # SSH private key (git-ignored)
├── devops-key.pub       # SSH public key (git-ignored)
├── terraform.tfstate    # Terraform state (git-ignored)
└── README.md
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) installed
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/) installed
- [AWS CLI](https://aws.amazon.com/cli/) configured with valid credentials
- An SSH key pair (see setup below)

## Getting Started

### 1. Generate an SSH Key Pair

```bash
ssh-keygen -t rsa -b 2048 -f devops-key -N ""
```

### 2. Provision Infrastructure with Terraform

```bash
terraform init
terraform plan
terraform apply
```

Terraform will output the public IP of the newly created EC2 instance.

### 3. Update Ansible Inventory

Replace the IP address in `inventory.ini` with the output from the previous step:

```ini
[monitoring]
<INSTANCE_IP> ansible_user=ubuntu ansible_ssh_private_key_file=./devops-key ansible_ssh_common_args='-o StrictHostKeyChecking=no'
```

### 4. Configure the Server with Ansible

```bash
ansible-playbook -i inventory.ini playbook.yml
```

This will:
1. Update packages
2. Install Docker and Docker Compose
3. Copy configuration files to the server
4. Start the Prometheus and Grafana containers

### 5. Access the Monitoring Stack

| Service      | URL                          | Default Credentials |
|--------------|------------------------------|---------------------|
| **Grafana**  | `http://<INSTANCE_IP>:3000`  | admin / admin       |
| **Prometheus** | `http://<INSTANCE_IP>:9090` | —                   |

## AWS Resources Created

- **EC2 Instance** (`t3.micro`) — Ubuntu-based monitoring server
- **Security Group** — allows inbound on ports 22 (SSH), 3000 (Grafana), 9090 (Prometheus)
- **Key Pair** — uploaded from locally generated SSH public key

## Cleanup

To tear down all AWS resources:

```bash
terraform destroy
```

## License

This project is open-source and available under the [MIT License](LICENSE).
