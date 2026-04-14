# Mini Finance Infrastructure

Infrastructure as Code (IaC) for deploying the Mini Finance static website to Microsoft Azure using Terraform and Ansible.

## Overview

This repository automates the provisioning and deployment of a static website on Azure. It uses Terraform to create the cloud infrastructure (VM, networking, security groups) and Ansible to configure the VM, install Nginx, and deploy the website content.

## Prerequisites

- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) installed and authenticated (`az login`)
- [Terraform](https://www.terraform.io/downloads) >= 1.0
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) >= 2.9
- SSH key pair at `~/.ssh/id_ed25519` and `~/.ssh/id_ed25519.pub`
- Azure subscription with permissions to create resources

## Repository Structure

```
.
├── ansible/
│   ├── inventory.ini          # Target VM configuration
│   └── site.yml               # Ansible playbook for deployment
├── terraform/
│   ├── main.tf                # Azure resources definition
│   ├── provider.tf            # Azure provider configuration
│   ├── variable.tf            # Input variables
│   └── output.tf              # Output values (public IP, etc.)
└── README.md                  # This file
```

## Quick Start

### 1. Provision Infrastructure

```bash
cd terraform/

# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Apply infrastructure
terraform apply
```

After successful apply, note the public IP output:
```bash
terraform output -raw public_ip
```

### 2. Update Ansible Inventory

Update `ansible/inventory.ini` with the public IP from Terraform:

```ini
[web]
<YOUR_PUBLIC_IP>

[web:vars]
ansible_user=azureuser
ansible_ssh_private_key_file=~/.ssh/id_ed25519
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
```

### 3. Deploy Application

```bash
cd ansible/

# Run deployment playbook
ansible-playbook -i inventory.ini site.yml
```

The playbook will:
- Install and configure Nginx
- Clone the Mini Finance repository
- Deploy site files to `/var/www/html/`
- Verify the site is accessible via HTTP 200 check

### 4. Access the Site

Open your browser and navigate to the public IP address displayed in the Terraform output.

## Infrastructure Details

### Azure Resources Created

- **Resource Group**: Container for all resources
- **Virtual Network**: `10.0.0.0/16` address space
- **Subnet**: `10.0.1.0/24` for VM deployment
- **Network Security Group**: Allows inbound traffic on ports 22 (SSH) and 80 (HTTP)
- **Public IP**: Static IP for the VM
- **Network Interface**: Connects VM to VNet and Public IP
- **Linux VM**: Ubuntu 22.04 LTS with SSH key authentication

### VM Configuration

- **Size**: Standard_D2als_v6 (2 vCPUs, 4 GB RAM)
- **OS**: Ubuntu 22.04 LTS (Jammy Jellyfish)
- **Authentication**: SSH keys only (password authentication disabled)
- **Disk**: Standard_LRS (locally redundant storage)

## Configuration

### Terraform Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `location` | Azure region | `centralindia` |
| `resource_group_name` | Resource group name | `rg-mini-finance` |
| `admin_username` | VM admin username | `azureuser` |
| `ssh_public_key_path` | Path to SSH public key | `~/.ssh/id_ed25519.pub` |
| `vm_size` | Azure VM SKU | `Standard_D2als_v6` |

Customize by creating a `terraform.tfvars` file:

```hcl
location = "eastus"
vm_size  = "Standard_B1s"
```

## Cleanup

To destroy all Azure resources:

```bash
cd terraform/
terraform destroy
```

## Troubleshooting

### Terraform fails with authentication error
- Ensure you've run `az login` and selected the correct subscription
- Verify your Azure account has permission to create resources

### Ansible connection fails
- Verify the public IP in `inventory.ini` matches Terraform output
- Ensure SSH key exists at `~/.ssh/id_ed25519`
- Check that the VM is running in Azure Portal

### Website returns 403 Forbidden
- Ansible playbook sets ownership to `www-data:www-data`
- Verify Nginx service is running: `sudo systemctl status nginx`

## Security Notes

- **NSG Rules**: Currently allows SSH from any IP (`*`)
  - For production, restrict to your specific IP: `source_address_prefix = "YOUR_IP/32"`
- **SSH Keys**: Password authentication is disabled; only SSH key access is permitted
- **HTTP Only**: The site runs on port 80 (HTTP)
  - For production, consider adding HTTPS/TLS termination

## Source Code

The Mini Finance website source code is cloned from: https://github.com/pravinmishraaws/mini_finance.git
