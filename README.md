# AWS Solutions Architect Associate Bootcamp ☁️

Hands-on AWS Solutions Architect Associate Bootcamp using Terraform and Infrastructure as Code best practices.

## Overview

This repository documents my learning journey toward the **AWS Certified Solutions Architect – Associate (SAA-C03)** certification.

The bootcamp focuses on designing, building, securing, and operating cloud architectures through practical exercises and real-world scenarios.

The objective is to develop a strong understanding of AWS services, architectural trade-offs, and best practices while applying **Infrastructure as Code (IaC)** principles.

Each architecture is progressively implemented, deployed, tested, and documented, with particular attention to security, resilience, scalability, and cost optimization.

## Completed Labs

| Lab | Architecture | Key AWS Services | Status |
|---|---|---|---|
| Lab 01 | AWS VPC & Public Networking | VPC, Subnets, Internet Gateway, Route Tables | ✅ Completed |
| Lab 02 | Highly Available & Auto-Scaling Web Architecture | EC2, EBS, ALB, ASG, IAM, Systems Manager, PrivateLink, CloudWatch | ✅ Completed |

### Lab 01 — AWS VPC & Public Networking

Build a foundational AWS network infrastructure using Terraform.

- Custom VPC with DNS support.
- Public subnets across two Availability Zones.
- Internet Gateway and public routing.
- Dynamic Availability Zone discovery.
- IAM deployment permissions.
- Infrastructure lifecycle management.

### Lab 02 — Highly Available & Auto-Scaling Web Architecture

Design and deploy a secure, highly available, and automatically scaling web infrastructure.

- Multi-AZ VPC with public and private subnets.
- Private EC2 instances with encrypted EBS volumes and IMDSv2.
- Secure administration through Systems Manager without SSH or public IP addresses.
- Private AWS service connectivity through Interface VPC Endpoints.
- Internet-facing Application Load Balancer.
- EC2 Launch Template and Multi-AZ Auto Scaling Group.
- Automatic instance replacement and self-healing.
- CPU-based Target Tracking Scaling.
- Automated scale-out and scale-in validation.
- Cost-aware infrastructure design and cleanup.

## Learning Objectives

- **Networking:** VPC, Subnets, Routing, NAT Gateway, VPC Endpoints, and DNS.
- **Compute:** EC2, Auto Scaling, Elastic Load Balancing, and Serverless.
- **Storage:** S3, EBS, EFS, and storage lifecycle management.
- **Databases:** RDS, Aurora, DynamoDB, and caching.
- **Security:** IAM, encryption, access control, and least privilege.
- **High Availability & Resilience:** Multi-AZ architectures, fault tolerance, and disaster recovery.
- **Monitoring & Operations:** CloudWatch, CloudTrail, and observability.
- **Cost Optimization:** AWS pricing models, resource sizing, and cost-aware design.

## Practical Skills Acquired

| Domain | Hands-On Experience |
|---|---|
| Networking | VPC design, subnet segmentation, routing, Internet Gateways, VPC Endpoints |
| Compute | EC2, Launch Templates, User Data, application bootstrap |
| Storage | Encrypted EBS gp3 volumes |
| Security | IAM Roles, Instance Profiles, Security Groups, IMDSv2, Session Manager |
| Load Balancing | Application Load Balancers, Listeners, Target Groups, Health Checks |
| High Availability | Multi-AZ application infrastructure |
| Resilience | Automatic instance replacement and self-healing |
| Scalability | Auto Scaling Groups and Target Tracking Scaling |
| Monitoring | CloudWatch metrics, alarms, and Auto Scaling activities |
| Infrastructure as Code | Terraform data sources, dependencies, lifecycle rules, and state management |
| Troubleshooting | IAM authorization errors, resource dependencies, and deployment validation |
| Cost Optimization | Cost-aware service selection, capacity limits, and infrastructure cleanup |

This section evolves as new labs are completed and additional AWS services are explored.

## Tools & Technologies

- **Cloud Platform:** Amazon Web Services (AWS)
- **Infrastructure as Code:** Terraform
- **Authentication:** AWS IAM Identity Center (SSO)
- **Automation:** AWS CLI, PowerShell, Bash
- **Operating System:** Amazon Linux 2023
- **Version Control:** Git & GitHub
- **Architecture:** AWS Well-Architected Framework
- **Documentation:** Markdown, AWS architecture diagrams, and hand-drawn sketchnotes

## Hands-On Approach

Each lab follows a consistent workflow:

**Understand → Design → Prepare IAM Permissions → Implement → Deploy → Validate → Clean Up → Document**

Labs may include:

- Terraform infrastructure configurations
- AWS architecture diagrams
- Hand-drawn sketchnotes
- IAM deployment policies
- Automated instance bootstrap scripts
- Technical explanations and key takeaways
- Functional infrastructure testing
- Resilience and scalability testing
- Troubleshooting notes and lessons learned
- Cost optimization decisions

Architectures are not only deployed but also tested to validate their actual behavior under different operational conditions.

## Repository Organization

Each lab is organized in its own directory with dedicated documentation and supporting resources.

```text
aws-architect-bootcamp/
├── README.md
├── .gitignore
├── lab-01-*/
│   ├── README.md
│   ├── *.tf
│   └── img/
│       ├── Architecture diagram
│       └── Workflow sketchnote
├── lab-02-*/
│   ├── README.md
│   ├── *.tf
│   ├── img/
│   │   ├── Architecture diagram
│   │   └── Workflow sketchnote
│   ├── scripts/
│       └── user-data-bootstrap.sh
└── ...
```

Explore the individual lab directories for implementation details, architecture diagrams, validation procedures, troubleshooting notes, and learning outcomes.

## Certification Focus

The bootcamp is aligned with the four domains of the **AWS Certified Solutions Architect – Associate (SAA-C03)** exam:

| Domain | Focus |
|---|---|
| Design Secure Architectures | Identity, access management, and data protection |
| Design Resilient Architectures | High availability, scalability, and disaster recovery |
| Design High-Performing Architectures | Compute, storage, networking, and databases |
| Design Cost-Optimized Architectures | Efficient resource selection and cost management |

## Guiding Principles

- **Security by Design:** Apply least privilege principles and protect sensitive information.
- **Infrastructure as Code:** Favor reproducible, version-controlled deployments.
- **Architecture First:** Understand design decisions and service trade-offs before implementation.
- **Hands-On Learning:** Reinforce theory through practical implementation.
- **Operational Validation:** Test infrastructure behavior rather than relying solely on successful deployments.
- **Resilience:** Design architectures capable of recovering from failures.
- **Cost Awareness:** Monitor usage and clean up unnecessary resources.
- **Continuous Improvement:** Document lessons learned and refine solutions.

## Security & Cost Management

All labs are designed for dedicated learning environments.

- AWS authentication is managed through IAM Identity Center rather than long-lived access keys.
- IAM permissions are prepared to cover the infrastructure lifecycle.
- Terraform state files, credentials, and sensitive configurations are excluded from version control.
- Billable resources are destroyed after hands-on sessions.
- Architecture simplifications and production improvement opportunities are documented in each lab.

The architectures demonstrate production-oriented principles but may include intentional simplifications for learning and cost optimization.

---

*Building practical AWS architecture skills, one concept at a time.*