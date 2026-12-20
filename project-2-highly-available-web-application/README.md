# Project 2: Highly Available Web Application on AWS

## Overview

Designed and deployed a highly available web application infrastructure on AWS using multiple Availability Zones, an Application Load Balancer, EC2 instances, and an Auto Scaling Group.

The project demonstrates how to build resilient web infrastructure that can distribute incoming traffic, replace unhealthy instances, and scale based on CPU utilization.

## Architecture

The infrastructure uses:

- One custom Amazon VPC.
- Two public subnets across two Availability Zones.
- Two private subnets across two Availability Zones.
- Internet-facing Application Load Balancer.
- EC2 web servers running Nginx in private subnets.
- Auto Scaling Group managing EC2 instances.
- CloudWatch metrics and alarms for monitoring and scaling.

## AWS Services Used

| Service | Purpose |
|---|---|
| Amazon VPC | Network isolation |
| Subnets | Network segmentation across Availability Zones |
| Internet Gateway | Internet connectivity for public resources |
| Security Groups | Network traffic control |
| Amazon EC2 | Web server compute |
| Amazon Machine Image (AMI) | Reusable Nginx server image |
| Application Load Balancer | Distributes incoming HTTP traffic |
| Target Groups | Registers and monitors web servers |
| Auto Scaling Group | Maintains desired instance capacity |
| Amazon CloudWatch | Monitors CPU utilization and scaling alarms |

## Network Configuration

**VPC CIDR:** `10.0.0.0/16`

| Subnet | CIDR | Availability Zone | Type |
|---|---|---|---|
| Public Subnet 1 | `10.0.1.0/24` | eu-north-1a | Public |
| Private Subnet 1 | `10.0.2.0/24` | eu-north-1a | Private |
| Public Subnet 2 | `10.0.3.0/24` | eu-north-1b | Public |
| Private Subnet 2 | `10.0.4.0/24` | eu-north-1b | Private |

## High Availability

The Application Load Balancer distributes incoming requests across EC2 instances in two Availability Zones.

The web servers run in private subnets and accept HTTP traffic only from the ALB security group.

## Auto Scaling Configuration

- Minimum capacity: 2 instances
- Desired capacity: 2 instances
- Maximum capacity: 4 instances
- Scaling policy: Target tracking
- CPU utilization target: 50%
- Instance warm-up: 300 seconds

## Testing and Verification

The following tests were performed:

1. Accessed the application through the ALB DNS endpoint.
2. Verified traffic distribution across instances in both Availability Zones.
3. Manually terminated an EC2 instance.
4. Verified that the Auto Scaling Group automatically launched a replacement.
5. Confirmed that the replacement instance passed health checks.
6. Verified CloudWatch CPU utilization metrics.
7. Confirmed that target-tracking CloudWatch alarms were created.

## Key Learnings

- Designing multi-AZ AWS infrastructure.
- Separating public and private network resources.
- Configuring Application Load Balancers and target groups.
- Using AMIs to create reusable server configurations.
- Automating instance replacement with Auto Scaling.
- Monitoring infrastructure with CloudWatch.
- Implementing CPU-based target-tracking scaling policies.

## Cost Optimization

A NAT Gateway was intentionally avoided to reduce infrastructure costs during this learning project.

The project used a preconfigured AMI to deploy Nginx web servers without requiring package downloads during private instance startup.

## Environment

- AWS Region: Europe (Stockholm) — `eu-north-1`
- Operating System: Ubuntu 24.04 LTS
- Web Server: Nginx
- Instance Type: `t3.micro`

---

**Project Status:** Infrastructure deployed and verification completed.
