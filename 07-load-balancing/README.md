# AWS Application Load Balancer — Hands-on Project

## 1. Project Overview

This project demonstrates how to configure an AWS Application Load Balancer (ALB) to distribute incoming HTTP traffic across two private EC2 web servers deployed in separate Availability Zones.

The project also demonstrates target health monitoring, unhealthy instance detection, traffic continuity, and automatic recovery.

**Objective:** Understand how load balancing improves application availability and distributes traffic across multiple backend servers.

## 2. Architecture

```mermaid
flowchart TD
    U[Internet Users] --> ALB[Application Load Balancer]
    ALB --> TG[Target Group]
    TG --> A[EC2 Server A - Private Subnet - AZ 1a]
    TG --> B[EC2 Server B - Private Subnet - AZ 1b]
    A --> NA[Nginx Web Server]
    B --> NB[Nginx Web Server]
```

## 3. AWS Services Used

- Amazon VPC
- Application Load Balancer
- Amazon EC2
- Target Groups
- Security Groups
- Nginx

## 4. Network and Load Balancer Configuration

| Component | Configuration |
|---|---|
| Region | eu-north-1 (Stockholm) |
| Load Balancer | lb-web-alb |
| Load Balancer Type | Application Load Balancer |
| Scheme | Internet-facing |
| IP Address Type | IPv4 |
| Availability Zones | eu-north-1a and eu-north-1b |
| Listener | HTTP : 80 |
| Target Group | lb-web-servers-tg |
| Target Protocol | HTTP : 80 |
| Stickiness | Disabled |
| Health Check Path | / |
| Health Check Protocol | HTTP |

## 5. Backend EC2 Configuration

Two EC2 instances were configured as backend web servers.

| Instance | Availability Zone | Web Server Response |
|---|---|---|
| Server A | eu-north-1a | Hello from Server A |
| Server B | eu-north-1b | Hello from Server B |

Both instances run Ubuntu and Nginx.

The EC2 instances are deployed in private subnets and do not require public IP addresses to receive traffic from the ALB.

## 6. Security Configuration

### ALB Security Group

- Allows inbound HTTP traffic on port 80 from the internet.
- Allows outbound traffic using the default outbound rule.

### EC2 Security Group

- Allows inbound HTTP traffic on port 80 from the ALB security group.
- Does not expose the backend web servers directly to the internet.

This creates a controlled traffic path:

Internet → ALB → Private EC2 Instances

## 7. Implementation

1. Configured the VPC with public and private subnets across two Availability Zones.
2. Created the ALB security group.
3. Configured the EC2 security group to accept HTTP traffic from the ALB security group.
4. Prepared two EC2 instances with Nginx installed and running.
5. Configured different homepage responses on each server.
6. Created a target group using HTTP on port 80.
7. Registered both EC2 instances as targets.
8. Created an internet-facing Application Load Balancer.
9. Configured an HTTP listener forwarding traffic to the target group.
10. Verified that both registered targets became healthy.

## 8. Testing and Verification

### Test 1 — Website Accessibility

Accessed the application through the ALB DNS name.

Verified that responses from both backend servers could be received:

- Hello from Server A
- Hello from Server B

### Test 2 — Target Health Monitoring

Verified that both EC2 instances were initially healthy in the target group.

### Test 3 — Simulated Backend Failure

Stopped Nginx on Server A:

```bash
sudo systemctl stop nginx
```

The ALB health checks detected the failure and marked Server A unhealthy.

### Test 4 — Traffic Continuity

Accessed the application through the ALB while Server A was unhealthy.

Verified that Server B continued serving requests.

### Test 5 — Backend Recovery

Restarted Nginx on Server A:

```bash
sudo systemctl start nginx
```

After successful health checks, Server A returned to a healthy state.

Both targets were healthy again.

## 9. Results

The practical successfully demonstrated:

- HTTP traffic distribution across multiple EC2 instances.
- Communication between a public ALB and private backend instances.
- Target group health checks.
- Detection and removal of unhealthy targets from normal traffic routing.
- Continued application availability through a healthy target.
- Automatic recovery of a previously unhealthy target.

## 10. Key Learnings

- An Application Load Balancer operates at Layer 7.
- A target group defines the backend resources that receive traffic.
- Health checks help the ALB identify whether backend targets are responding.
- Private EC2 instances can receive application traffic through an internet-facing ALB without having public IP addresses.
- Security group references can restrict backend access to the load balancer.
- Health-based routing helps maintain application availability during backend failures.

## 11. Screenshots and Evidence

Screenshots will be added after collecting the actual AWS console evidence:

- ALB configuration and active state.
- Target group showing both healthy instances.
- Browser response from Server A.
- Browser response from Server B.
- Target group showing Server A as unhealthy during the failure test.
- Browser response from Server B during Server A's failure.
- Target group showing both instances healthy after recovery.

## 12. Cost and Cleanup

This was a learning environment, not a production deployment.

AWS resources should be reviewed and cleaned up after the practical to avoid unnecessary ongoing charges.

No production HTTPS listener, custom domain, or WAF configuration was implemented in this exercise.
