$readme = @'

\# Project 3: Three-Tier AWS Architecture with Terraform



\## Overview

A three-tier AWS web application infrastructure provisioned using Terraform.



\## Architecture

Internet

&#x20;  |

Application Load Balancer

&#x20;  |

&#x20;  +-------------------+

&#x20;  |                   |

EC2 App Server 1    EC2 App Server 2

&#x20;  |                   |

&#x20;  +---------+---------+

&#x20;            |

&#x20;      Private RDS MySQL



\## AWS Services

\- Amazon VPC

\- EC2

\- Application Load Balancer

\- Amazon RDS MySQL 8.4

\- IAM

\- AWS Systems Manager

\- AWS Secrets Manager

\- VPC Endpoints

\- Terraform



\## Infrastructure

| Component | Configuration |

|---|---|

| Region | eu-north-1 |

| VPC CIDR | 10.0.0.0/16 |

| Availability Zones | 2 |

| Subnets | 6 |

| EC2 | 2 x t3.micro |

| Database | MySQL 8.4 |

| RDS | db.t3.micro |

| Storage | 20 GB gp3 |



\## Network Security

\- Public subnets host the ALB.

\- Application servers run in private subnets.

\- Database runs in private database subnets.

\- App traffic is restricted to the ALB security group.

\- Database traffic is restricted to the app security group.

\- No NAT Gateway deployed.

\- SSM VPC endpoints provide private management access.



\## Terraform Structure

\- main.tf

\- provider.tf

\- variables.tf

\- outputs.tf

\- modules/vpc/

\- modules/subnets/



\## Implementation

1\. Created a custom VPC.

2\. Created six subnets across two Availability Zones.

3\. Configured route tables and Internet Gateway.

4\. Configured security groups.

5\. Deployed an Application Load Balancer.

6\. Deployed two private EC2 instances.

7\. Configured IAM and Systems Manager.

8\. Created private SSM endpoints.

9\. Deployed a private RDS MySQL database.



\## Verification

\- Both EC2 instances running.

\- Both ALB targets healthy.

\- Application accessible through ALB DNS.

\- SSM connectivity verified.

\- EC2-to-RDS TCP connectivity verified.

\- MySQL authentication test remains unresolved.



\## Terraform Commands

```bash

terraform init

terraform validate

terraform plan

terraform apply

terraform destroy

