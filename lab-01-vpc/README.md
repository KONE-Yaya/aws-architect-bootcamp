# Lab 01 — AWS VPC & Public Networking

**AWS Solutions Architect Associate Bootcamp | Terraform | IAM Identity Center**

## Overview

Deploy a foundational AWS network using Terraform, with two public subnets across different Availability Zones, an Internet Gateway, and a shared public route table.

**Region:** `eu-west-3` (Paris)  
**Status:** Completed — deployed, validated, and destroyed.

## Architecture

![AWS VPC Architecture](img/lab-01-vpc-architecture.png)

### Architecture Sketchnote

A visual summary of the AWS resources, their relationships, and the complete lab workflow.

![Lab 01 Sketchnote](img/workflow-lab-01-vps.png)

## Infrastructure

| Resource | Configuration |
|---|---|
| VPC | `10.10.0.0/16` |
| Public Subnet A | `10.10.1.0/24` |
| Public Subnet B | `10.10.2.0/24` |
| Availability Zones | 2 distinct AZs |
| Internet Gateway | Attached to the VPC |
| Public Route Table | `0.0.0.0/0 → IGW` |
| Subnet Associations | Both public subnets |

**Total:** 8 Terraform resources.

## Tech Stack

- **AWS:** VPC, Subnets, Internet Gateway, Route Tables
- **Terraform:** Infrastructure as Code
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

- A **VPC** is regional; each **Subnet** belongs to one Availability Zone.
- Multiple public subnets can share a **Route Table**.
- A public subnet needs a route to an **Internet Gateway** for direct Internet routing.
- Terraform manages resource dependencies through references.
- **IAM least privilege** must cover both deployment and cleanup.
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

**Next:** Lab 02 — Amazon EC2 in a Public Subnet.