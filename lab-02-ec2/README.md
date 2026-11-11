# Lab 01 - AWS VPC & Public Networking

**AWS Solutions Architect Associate Bootcamp | Terraform**

## Overview

Deploy a foundational AWS network infrastructure for **NovaTech** using Terraform, featuring a custom VPC, two public subnets distributed across different Availability Zones, an Internet Gateway, and a shared public route table.

The infrastructure enables public Internet routing, automatic public IPv4 address assignment for launched instances, and DNS support within the VPC.

**Region:** `eu-west-3` (Paris)  

## Architecture

![AWS VPC Architecture](img/lab-01-vpc-architecture.png)

### Sketchnote

A visual summary of the AWS resources, their relationships, and the complete lab workflow.

![Lab 01 Sketchnote](img/workflow-lab-01-vps.png)

## Infrastructure

| Resource | Configuration |
|---|---|
| VPC | `novatech-lab-vpc` - `10.10.0.0/16` |
| DNS Support | Enabled |
| DNS Hostnames | Enabled |
| Public Subnet A | `novatech-public-subnet-a` - `10.10.1.0/24` |
| Public Subnet B | `novatech-public-subnet-b` - `10.10.2.0/24` |
| Availability Zones | First 2 available AZs, dynamically selected |
| Auto-assign Public IPv4 | Enabled on both public subnets |
| Internet Gateway | `novatech-lab-igw` - attached to the VPC |
| Public Route Table | `novatech-public-rtb` |
| Default Route | `0.0.0.0/0 → Internet Gateway` |
| Route Table Associations | Both public subnets |

**Total:** 8 Terraform-managed resources + 1 AWS Availability Zones data source.

### Terraform Resources

| Terraform Resource | Count |
|---|---:|
| `aws_vpc` | 1 |
| `aws_subnet` | 2 |
| `aws_internet_gateway` | 1 |
| `aws_route_table` | 1 |
| `aws_route` | 1 |
| `aws_route_table_association` | 2 |
| **Total** | **8** |

The `aws_availability_zones` data source retrieves available Availability Zones dynamically. The first two returned zones are assigned to the public subnets through Terraform local values.

## Tech Stack

- **AWS:** VPC, Subnets, Internet Gateway, Route Tables, Availability Zones
- **Terraform:** Infrastructure as Code, data sources, local values, and resource dependencies
- **AWS IAM Identity Center:** SSO authentication without long-lived access keys
- **AWS CLI:** Identity verification and resource inspection

## Getting Started

**Prerequisites:** Terraform, AWS CLI, and an AWS profile with the required EC2 networking permissions.

```powershell
aws sso login --profile bootcamp

$env:AWS_PROFILE = "bootcamp"

terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

### Cleanup

```powershell
terraform plan -destroy
terraform destroy
```

Always review the Terraform plan before applying or destroying resources.

## Key Learnings

- A **VPC** is a regional resource, while each **Subnet** belongs to a single Availability Zone.
- Terraform **data sources** allow dynamic discovery of available AWS Availability Zones.
- **Local values** simplify configuration by reusing dynamically retrieved AZ names.
- Enabling **DNS support and DNS hostnames** provides DNS resolution capabilities within the VPC.
- `map_public_ip_on_launch = true` enables automatic public IPv4 address assignment for instances launched in the public subnets.
- Multiple public subnets can share a single **Route Table**.
- A default route (`0.0.0.0/0`) pointing to an **Internet Gateway** enables Internet routing for public subnets.
- Terraform manages **resource dependencies** automatically through references.
- **IAM least privilege** must cover both infrastructure deployment and cleanup.
- Terraform state and AWS credentials must never be committed to Git.

### Troubleshooting Highlight

During `terraform destroy`, the custom IAM permission set was missing `ec2:DescribeNetworkInterfaces`, resulting in an `UnauthorizedOperation` error.

Adding this read permission allowed Terraform to complete the cleanup.

**Lesson:** A successful `terraform apply` does not guarantee that `terraform destroy` has all the required IAM permissions.

## Result

- **Deployment:** `8 added, 0 changed, 0 destroyed`
- **Cleanup:** `8 destroyed`
- **Final state:** No lab infrastructure remaining

---