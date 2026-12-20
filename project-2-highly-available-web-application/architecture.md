# Architecture – Highly Available Web Application

## Traffic Flow

1. Users send HTTP requests over the internet.
2. The internet-facing Application Load Balancer receives requests through the public subnets.
3. The ALB forwards requests to healthy EC2 instances in private subnets.
4. Nginx serves the web application from the EC2 instances.
5. The Auto Scaling Group maintains the desired number of instances and replaces unhealthy instances.
6. Amazon CloudWatch monitors CPU utilization and supports target-tracking scaling.

## Architecture Components

| Component | Configuration |
|---|---|
| VPC | 10.0.0.0/16 |
| Public subnets | 10.0.1.0/24, 10.0.3.0/24 |
| Private subnets | 10.0.2.0/24, 10.0.4.0/24 |
| Availability Zones | eu-north-1a, eu-north-1b |
| Load Balancer | Application Load Balancer |
| Compute | EC2 running Nginx |
| Scaling | Auto Scaling Group |
| Monitoring | CloudWatch |

## Design Decisions

- Public subnets host the internet-facing load balancer.
- Private subnets host application servers.
- EC2 instances accept HTTP traffic only from the ALB security group.
- A preconfigured AMI avoids the need for NAT Gateway access during instance startup.
- Auto Scaling maintains a minimum of two instances across the two Availability Zones.
