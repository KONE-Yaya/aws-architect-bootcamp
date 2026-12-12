# Lab 02 - AWS EC2 Highly Available & Auto-Scaling Web Architecture

**AWS Solutions Architect Associate Bootcamp | Terraform**

## Overview

Deploy a secure, highly available, and automatically scaling web infrastructure using Terraform, featuring a custom VPC, public and private subnets distributed across two Availability Zones, an Application Load Balancer, and an EC2 Auto Scaling Group.

The infrastructure provides public access to a web application while keeping application instances isolated in private subnets, without public IP addresses, SSH access, or a NAT Gateway.

AWS Systems Manager enables secure instance administration through VPC Interface Endpoints, while Amazon CloudWatch and EC2 Auto Scaling provide automatic instance replacement and dynamic capacity management.

**Region:** `eu-west-3` (Paris)

## Architecture

![AWS EC2 ASG ALB Architecture](img/lab-02-ec2-asg-alb-architecture.png)

### Sketchnote

A visual summary of the AWS resources, their relationships, the progressive infrastructure deployment, and the complete lab workflow.

![Lab 02 Sketchnote](img/workflow-lab-02-ec2-asg-alb.png)

## Infrastructure

### Network Foundation

| Resource | Configuration |
|---|---|
| VPC | `10.20.0.0/16` |
| DNS Support | Enabled |
| DNS Hostnames | Enabled |
| Public Subnet A | `10.20.1.0/24` |
| Public Subnet B | `10.20.2.0/24` |
| Private Subnet A | `10.20.11.0/24` |
| Private Subnet B | `10.20.12.0/24` |
| Availability Zones | First 2 available AZs, dynamically selected |
| Internet Gateway | Attached to the VPC |
| Public Route Table | Shared by both public subnets |
| Public Default Route | `0.0.0.0/0 → Internet Gateway` |
| Private Route Table | Shared by both private subnets |
| Private Routes | Local VPC traffic only |
| NAT Gateway | None |

### EC2 & Launch Template

| Resource | Configuration |
|---|---|
| Operating System | Amazon Linux 2023 |
| Instance Type | `t3.micro` |
| Architecture | x86_64 |
| Deployment | Private subnets across two AZs |
| Public IPv4 Address | Disabled |
| Root Volume | 8 GiB |
| EBS Volume Type | `gp3` |
| EBS Encryption | Enabled |
| IMDSv2 | Required |
| SSH Access | Disabled |
| Instance Profile | EC2 role with Systems Manager permissions |
| User Data | `scripts/user-data-bootstrap.sh` |
| Web Server | Python HTTP Server |
| Service Management | systemd |
| Application Port | `8080` |

The Amazon Linux 2023 AMI is dynamically retrieved using a Terraform data source.

The Launch Template standardizes the configuration of all EC2 instances launched by the Auto Scaling Group.

The bootstrap script automatically configures a lightweight Python HTTP server, creates an HTML page displaying the instance hostname, and enables the `bootcamp-web` systemd service.

### Application Load Balancer

| Resource | Configuration |
|---|---|
| Load Balancer Type | Application Load Balancer |
| Scheme | Internet-facing |
| Availability Zones | 2 |
| Deployment | Public subnets |
| Listener | HTTP / `80` |
| Default Action | Forward to Target Group |
| Target Type | Instance |
| Target Protocol | HTTP |
| Target Port | `8080` |
| Health Check Path | `/` |
| Health Check Matcher | HTTP `200` |
| Health Check Interval | 30 seconds |
| Health Check Timeout | 5 seconds |
| Healthy Threshold | 2 |
| Unhealthy Threshold | 2 |

The Application Load Balancer distributes incoming HTTP requests across healthy EC2 instances deployed in private subnets.

### Auto Scaling Group

| Resource | Configuration |
|---|---|
| Launch Configuration | EC2 Launch Template |
| Minimum Capacity | 2 |
| Initial Desired Capacity | 2 |
| Maximum Capacity | 4 |
| Availability Zones | 2 |
| Subnets | Private Subnet A and B |
| Health Check Type | ELB |
| Health Check Grace Period | 300 seconds |
| Target Group Registration | Automatic |
| Instance Replacement | Automatic |

The Auto Scaling Group maintains the desired application capacity and automatically replaces terminated or unhealthy instances.

### Dynamic Scaling

| Resource | Configuration |
|---|---|
| Scaling Policy | Target Tracking Scaling |
| Metric | `ASGAverageCPUUtilization` |
| Target CPU Utilization | 50% |
| Estimated Instance Warmup | 120 seconds |
| Scale-out | Enabled |
| Scale-in | Enabled |
| Monitoring | Amazon CloudWatch |
| CloudWatch Alarms | Automatically managed by EC2 Auto Scaling |
| EC2 Monitoring | Basic Monitoring |

Terraform ignores subsequent changes to the desired capacity using a lifecycle rule, allowing AWS Auto Scaling to dynamically manage the number of running instances without Terraform resetting the capacity.

```hcl
lifecycle {
  ignore_changes = [desired_capacity]
}
```

### Systems Manager & IAM

| Resource | Configuration |
|---|---|
| Instance Administration | AWS Systems Manager Session Manager |
| VPC Endpoint Type | Interface |
| SSM Endpoint | `com.amazonaws.eu-west-3.ssm` |
| SSM Messages Endpoint | `com.amazonaws.eu-west-3.ssmmessages` |
| Private DNS | Enabled |
| Endpoint Deployment | Private Subnet A |
| EC2 IAM Role | `bootcamp-lab02-ec2-ssm-role` |
| Instance Profile | `bootcamp-lab02-instance-profile` |
| Managed IAM Policy | `AmazonSSMManagedInstanceCore` |
| Deployment Authentication | AWS IAM Identity Center |
| Deployment Permission Set | `BootcampVPCDeploy` |

Interface VPC Endpoints provide private connectivity to Systems Manager without requiring public IP addresses or a NAT Gateway.

For cost optimization, both Interface VPC Endpoints are deployed in a single Availability Zone. Multi-AZ endpoint deployment is identified as a future production improvement.

### Security Groups

| Source | Destination | Protocol / Port |
|---|---|---|
| Internet | ALB Security Group | HTTP / `80` |
| ALB Security Group | EC2 Security Group | HTTP / `8080` |
| EC2 Security Group | SSM Endpoint Security Group | HTTPS / `443` |

The infrastructure implements three dedicated Security Groups:

- **ALB Security Group:** allows incoming HTTP traffic from the Internet and outgoing HTTP traffic to the application instances.
- **EC2 Security Group:** allows application traffic exclusively from the ALB Security Group and outbound HTTPS traffic to the SSM endpoints.
- **SSM Endpoint Security Group:** allows incoming HTTPS traffic exclusively from the EC2 Security Group.

Security Group references provide controlled communication between infrastructure components without relying on fixed instance IP addresses.

### Terraform Resources

| Terraform Resource | Count |
|---|---:|
| `aws_vpc` | 1 |
| `aws_subnet` | 4 |
| `aws_internet_gateway` | 1 |
| `aws_route_table` | 2 |
| `aws_route` | 1 |
| `aws_route_table_association` | 4 |
| `aws_security_group` | 3 |
| `aws_vpc_security_group_ingress_rule` | 3 |
| `aws_vpc_security_group_egress_rule` | 2 |
| `aws_vpc_endpoint` | 2 |
| `aws_iam_role` | 1 |
| `aws_iam_role_policy_attachment` | 1 |
| `aws_iam_instance_profile` | 1 |
| `aws_lb` | 1 |
| `aws_lb_target_group` | 1 |
| `aws_lb_listener` | 1 |
| `aws_launch_template` | 1 |
| `aws_autoscaling_group` | 1 |
| `aws_autoscaling_policy` | 1 |
| **Total** | **32** |

**Total:** 32 Terraform-managed resources in the final architecture.

EC2 instances are dynamically created and managed by the Auto Scaling Group rather than individually managed as Terraform resources.

CloudWatch alarms associated with the Target Tracking Scaling Policy are automatically created and managed by AWS Auto Scaling.

Terraform data sources dynamically retrieve available Availability Zones, the Amazon Linux 2023 AMI, and the EC2 IAM trust policy document.

## Tech Stack

- **AWS:** VPC, EC2, EBS, Internet Gateway, Route Tables, Security Groups, Application Load Balancer, EC2 Auto Scaling, AWS PrivateLink, Systems Manager, IAM, CloudWatch.
- **Terraform:** Infrastructure as Code, data sources, resource dependencies, lifecycle rules, Launch Templates, and resource tagging.
- **AWS IAM Identity Center:** SSO authentication without long-lived access keys.
- **AWS CLI:** Identity verification, infrastructure inspection, health checks, and Auto Scaling activity monitoring.
- **Amazon Linux 2023:** Lightweight Linux environment for application hosting.
- **Bash:** Automated EC2 bootstrap and CPU load generation.
- **Python:** Lightweight HTTP web server.
- **systemd:** Application service lifecycle management.
- **PowerShell:** Terraform execution and infrastructure validation.

## Implementation Workflow

### Phase 1 - Network Foundation

- Created a custom VPC with DNS support.
- Deployed two public and two private subnets across different Availability Zones.
- Configured an Internet Gateway and shared public route table.
- Isolated private subnets from direct Internet access.
- Validated the network infrastructure.

### Phase 2 - Secure Private EC2

- Deployed an EC2 instance in a private subnet.
- Configured encrypted EBS storage and mandatory IMDSv2.
- Created an IAM role and Instance Profile.
- Configured Systems Manager Interface VPC Endpoints.
- Implemented restrictive Security Group rules.
- Validated secure administration through Session Manager.
- Verified the web application locally on port `8080`.

### Phase 3 - Application Load Balancer

- Deployed an internet-facing ALB across two public subnets.
- Created an HTTP Listener and Target Group.
- Registered the private EC2 instance.
- Configured application health checks.
- Restricted EC2 application traffic to the ALB Security Group.
- Validated public application accessibility through the ALB DNS name.

### Phase 4 - High Availability & Auto Scaling

- Created an EC2 Launch Template.
- Deployed a Multi-AZ Auto Scaling Group.
- Validated two new healthy EC2 instances.
- Progressively migrated from the standalone EC2 instance to the Auto Scaling Group.
- Removed the standalone EC2 instance and its manual Target Group attachment.
- Validated automatic instance replacement.
- Implemented and tested CPU-based Target Tracking Scaling.

## Getting Started

**Prerequisites:** Terraform, AWS CLI, an AWS IAM Identity Center profile, and the required deployment permissions for EC2, VPC, IAM, Elastic Load Balancing, Auto Scaling, and CloudWatch.

Ensure that the custom deployment permission set is assigned and provisioned before running Terraform.

```powershell
aws sso login --profile bootcamp

$env:AWS_PROFILE = "bootcamp"

aws sts get-caller-identity

terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

### Access the Application

Retrieve the public Application Load Balancer URL:

```powershell
terraform output -raw alb_url
```

Open the returned URL in a web browser or test it using:

```powershell
curl.exe (terraform output -raw alb_url)
```

Expected application content:

```text
AWS Bootcamp - Lab 02

Private EC2 running on Amazon Linux 2023

Hostname: ip-10-20-xx-xx
```

The hostname identifies the EC2 instance handling the HTTP request.

### Check Target Group Health

```powershell
$targetGroupArn = terraform output -raw target_group_arn

aws elbv2 describe-target-health `
  --target-group-arn $targetGroupArn `
  --region eu-west-3 `
  --profile bootcamp
```

Expected target health status:

```json
{
  "HealthCheckPort": "8080",
  "TargetHealth": {
    "State": "healthy"
  }
}
```

### Check Auto Scaling Group

```powershell
$asgName = terraform output -raw asg_name

aws autoscaling describe-auto-scaling-groups `
  --auto-scaling-group-names $asgName `
  --query "AutoScalingGroups[0].Instances[*].[InstanceId,AvailabilityZone,LifecycleState,HealthStatus]" `
  --output table `
  --region eu-west-3 `
  --profile bootcamp
```

Under normal operating conditions, the Auto Scaling Group maintains two healthy instances distributed across different Availability Zones.

### Cleanup

```powershell
terraform plan -destroy
terraform destroy
terraform state list
```

Always review the Terraform plan before applying or destroying resources.

Verify that no billable lab infrastructure remains, including EC2 instances, EBS volumes, Application Load Balancers, and Interface VPC Endpoints.

## Validation & Testing

### Secure Instance Administration

Connected to a private EC2 instance using AWS Systems Manager Session Manager without SSH access, public IP addresses, or a NAT Gateway.

Validated the application service:

```bash
sudo systemctl status bootcamp-web
```

Validated local HTTP connectivity:

```bash
curl http://localhost:8080
```

**Result:** The web service was active and returned the expected HTML page.

### Load Balancing

Accessed the application through the public Application Load Balancer DNS name and verified that the Target Group contained healthy instances.

Repeated HTTP requests to observe traffic distribution:

```powershell
$url = terraform output -raw alb_url

1..10 | ForEach-Object {
    curl.exe -s $url | Select-String "Hostname"
    Start-Sleep -Seconds 1
}
```

**Result:** HTTP requests were distributed across multiple private EC2 instances.

### Progressive Migration

Migrated from a standalone EC2 instance to a Multi-AZ Auto Scaling Group without intentionally interrupting application availability.

The migration consisted of three steps:

1. Deploy two additional EC2 instances through the Auto Scaling Group.
2. Validate the health and availability of all application instances.
3. Remove the standalone EC2 instance and its manual Target Group attachment.

**Result:** The application continued operating with two EC2 instances managed exclusively by the Auto Scaling Group.

### Self-Healing

Manually terminated one EC2 instance managed by the Auto Scaling Group while monitoring application availability.

```powershell
$url = terraform output -raw alb_url

while ($true) {
    $status = curl.exe -s -o NUL -w "%{http_code}" --max-time 5 $url
    Write-Host "$(Get-Date -Format 'HH:mm:ss') - HTTP $status"
    Start-Sleep -Seconds 2
}
```

Observed Auto Scaling activities:

```powershell
aws autoscaling describe-scaling-activities `
  --auto-scaling-group-name $asgName `
  --max-items 5 `
  --query "Activities[*].[StartTime,Description,StatusCode]" `
  --output table `
  --region eu-west-3 `
  --profile bootcamp
```

Successfully validated:

- Automatic detection of a terminated instance.
- Automatic provisioning of a replacement instance.
- Automatic registration in the Target Group.
- Application availability during the test.
- Restoration of the desired capacity of two instances.

**Result:** The Auto Scaling Group restored the infrastructure automatically without requiring a Terraform deployment.

### Dynamic Scaling

Generated controlled CPU load on both application instances using built-in Linux commands, without installing additional software.

```bash
for i in 1 2; do
  timeout 1200 yes > /dev/null &
done

wait
```

Observed CPU utilization, CloudWatch alarms, and Auto Scaling activities.

Stopped the CPU load:

```bash
pkill -x yes
```

Successfully validated:

- Increased average CPU utilization.
- Automatic scale-out.
- Automatic registration of additional healthy instances.
- Automatic scale-in after removing the CPU load.
- Return to the minimum capacity of two instances.

**Result:** The infrastructure dynamically adjusted its capacity according to application instance CPU utilization.

## Key Learnings

- A **Multi-AZ VPC architecture** provides the network foundation for highly available applications.
- **Public and private subnets** separate Internet-facing resources from internal application components.
- A private subnet does not require a **NAT Gateway** when the necessary AWS service connectivity is provided through VPC Endpoints.
- **AWS Systems Manager Session Manager** enables secure EC2 administration without inbound SSH access or public IP addresses.
- **Interface VPC Endpoints** provide private connectivity to supported AWS services through AWS PrivateLink.
- **IAM Roles and Instance Profiles** provide temporary AWS credentials to EC2 instances without storing static access keys.
- **IMDSv2** improves instance metadata security by requiring session-oriented requests.
- **EBS encryption** protects data stored on EC2 volumes.
- **Security Group references** enable controlled communication between application components without fixed IP addresses.
- **Security Groups are stateful**, allowing response traffic for permitted connections.
- An **Application Load Balancer** distributes HTTP traffic across healthy application instances.
- A **Listener** defines how incoming traffic is received and routed.
- A **Target Group** defines the backend resources receiving application traffic.
- **Health Checks** allow the load balancer to identify healthy and unhealthy application targets.
- A **Launch Template** standardizes EC2 instance configuration.
- **User Data** automates application initialization when new EC2 instances are launched.
- An **Auto Scaling Group** maintains application capacity and automatically replaces failed instances.
- **ELB Health Checks** allow Auto Scaling to consider application health in addition to EC2 instance health.
- **High Availability** reduces the impact of individual instance or Availability Zone failures.
- **Self-Healing** restores infrastructure capacity automatically after an instance failure.
- **Elasticity** allows infrastructure capacity to increase or decrease according to demand.
- **Target Tracking Scaling** adjusts capacity to maintain a metric around a defined target value.
- **CloudWatch Alarms** associated with Target Tracking Scaling are automatically managed by AWS Auto Scaling.
- Terraform **lifecycle rules** prevent conflicts between Infrastructure as Code and dynamically managed capacity.
- A successful `terraform plan` does not guarantee that all required IAM permissions are available for `terraform apply`.
- IAM deployment permissions must cover the entire infrastructure lifecycle, including resource creation, inspection, tagging, modification, and deletion.
- Terraform state, credentials, and sensitive configuration files must never be committed to Git.

### Troubleshooting Highlight - IAM Permissions

During the implementation, several Terraform operations failed because the custom IAM Identity Center permission set did not include all the required AWS API permissions.

Examples included:

| Missing Permission | Impact |
|---|---|
| `ec2:DescribeImages` | Unable to retrieve the Amazon Linux AMI |
| `ec2:CreateSecurityGroup` | Unable to create Security Groups |
| `ec2:CreateTags` | Unable to tag Security Groups and Security Group Rules |
| `ec2:RevokeSecurityGroupEgress` | Unable to remove default outbound rules |
| `ec2:DeleteSecurityGroup` | Unable to delete Security Groups |
| `ec2:CreateVpcEndpoint` | Unable to create Systems Manager VPC Endpoints |
| `ec2:DescribePrefixLists` | Unable to complete network resource inspection |
| `ec2:DescribeInstanceCreditSpecifications` | Unable to refresh EC2 instance configuration |
| `iam:CreateRole` | Unable to create the EC2 IAM role |
| `iam:ListRolePolicies` | Unable to inspect IAM role policies |

The deployment permission set was progressively consolidated to cover the required operations across VPC, EC2, IAM, Elastic Load Balancing, Auto Scaling, and CloudWatch.

Read permissions were simplified using region-scoped `ec2:Describe*` and `autoscaling:Describe*` statements to reduce recurring authorization errors during Terraform state refresh.

**Lesson:** IAM permissions should be anticipated before implementing infrastructure, including permissions required by Terraform providers and dependent AWS API operations.

The custom deployment policy is intended for a dedicated learning environment and is not a fully validated production least-privilege policy.

### Troubleshooting Highlight - Terraform Dependencies

During the Auto Scaling migration, Terraform reported a `Reference to undeclared resource` error because the standalone EC2 resource had been removed while its Target Group attachment still referenced it.

Removing the obsolete Target Group attachment and standalone EC2 outputs resolved the issue.

The Auto Scaling Group now manages Target Group registration automatically.

**Lesson:** Removing a Terraform resource requires reviewing its dependencies and eliminating obsolete references throughout the configuration.

## Cost Optimization

The following decisions were implemented to control infrastructure costs:

- Small `t3.micro` EC2 instances.
- No NAT Gateway.
- Lightweight Python application without external dependencies.
- Basic EC2 monitoring.
- Maximum Auto Scaling capacity limited to four instances.
- Systems Manager Interface VPC Endpoints deployed in a single Availability Zone.
- Controlled and time-limited CPU load tests.
- Complete infrastructure destruction after hands-on sessions.

EC2 instances, EBS volumes, Application Load Balancers, public IPv4 addresses, Interface VPC Endpoints, and additional T3 CPU credits may generate charges while the infrastructure is deployed.

## Production Considerations

The architecture demonstrates production-oriented design principles while intentionally simplifying certain components for learning and cost optimization.

Potential future improvements include:

- Deploying Systems Manager Interface VPC Endpoints across multiple Availability Zones.
- Implementing HTTPS using AWS Certificate Manager.
- Configuring Amazon Route 53 for DNS management.
- Protecting the Application Load Balancer using AWS WAF.
- Enabling ALB access logs.
- Implementing centralized application and system logging.
- Enabling detailed EC2 monitoring for faster scaling reactions.
- Configuring a remote Terraform backend.
- Implementing automated infrastructure deployment using CI/CD.
- Further restricting IAM deployment permissions.
- Performing application performance and capacity testing.

The application tier is highly available across two Availability Zones. However, the Systems Manager endpoint infrastructure remains dependent on a single Availability Zone.

## Result

| Validation | Status |
|---|---|
| Multi-AZ VPC Infrastructure | Passed |
| Private EC2 Deployment | Passed |
| Encrypted EBS Storage | Passed |
| IMDSv2 Configuration | Passed |
| Systems Manager Connectivity | Passed |
| Application Bootstrap | Passed |
| Application Load Balancer | Passed |
| Target Group Health Checks | Passed |
| HTTP Traffic Distribution | Passed |
| Launch Template | Passed |
| Multi-AZ Auto Scaling Group | Passed |
| Progressive EC2 Migration | Passed |
| Automatic Instance Replacement | Passed |
| Dynamic Scale-out | Passed |
| Dynamic Scale-in | Passed |
| Terraform Cleanup | Passed |

- **Final Infrastructure:** 32 Terraform-managed resources.
- **Application Availability:** Validated through the public ALB DNS name.
- **High Availability:** Validated across two Availability Zones.
- **Self-Healing:** Automatic instance replacement successfully tested.
- **Dynamic Scaling:** Automatic scale-out and scale-in successfully tested.
- **Cleanup:** `Destroy complete! Resources: 32 destroyed.`
- **Final state:** All 32 Terraform-managed lab resources successfully destroyed.
- **Lab Status:** Completed.

---