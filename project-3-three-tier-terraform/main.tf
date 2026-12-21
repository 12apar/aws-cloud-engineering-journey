module "vpc" {
  source = "./modules/vpc"

  cidr_block = "10.0.0.0/16"
  vpc_name   = "three-tier-vpc"
}
module "subnets" {
  source = "./modules/subnets"

  vpc_id = module.vpc.vpc_id

  availability_zones = [
    "eu-north-1a",
    "eu-north-1b"
  ]

  subnets = {
    public-1 = {
      cidr_block        = "10.0.1.0/24"
      availability_zone = "eu-north-1a"
      name              = "public-subnet-1"
    }

    public-2 = {
      cidr_block        = "10.0.2.0/24"
      availability_zone = "eu-north-1b"
      name              = "public-subnet-2"
    }

    app-1 = {
      cidr_block        = "10.0.11.0/24"
      availability_zone = "eu-north-1a"
      name              = "app-subnet-1"
    }

    app-2 = {
      cidr_block        = "10.0.12.0/24"
      availability_zone = "eu-north-1b"
      name              = "app-subnet-2"
    }

    db-1 = {
      cidr_block        = "10.0.21.0/24"
      availability_zone = "eu-north-1a"
      name              = "db-subnet-1"
    }

    db-2 = {
      cidr_block        = "10.0.22.0/24"
      availability_zone = "eu-north-1b"
      name              = "db-subnet-2"
    }
  }
}
resource "aws_internet_gateway" "main" {
  vpc_id = module.vpc.vpc_id

  tags = {
    Name = "three-tier-igw"
  }
}
resource "aws_route_table" "public" {
  vpc_id = module.vpc.vpc_id

  tags = {
    Name = "three-tier-public-rt"
  }
}
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}
resource "aws_route_table_association" "public_1" {
  subnet_id      = module.subnets.subnet_ids["public-1"]
  route_table_id = aws_route_table.public.id
}

# Public subnet 2 association
resource "aws_route_table_association" "public_2" {
  subnet_id      = module.subnets.subnet_ids["public-2"]
  route_table_id = aws_route_table.public.id
}

# Private application route table
resource "aws_route_table" "app" {
  vpc_id = module.vpc.vpc_id

  tags = {
    Name = "three-tier-app-rt"
  }
}

# Private database route table
resource "aws_route_table" "database" {
  vpc_id = module.vpc.vpc_id

  tags = {
    Name = "three-tier-database-rt"
  }
}

# Application subnet associations
resource "aws_route_table_association" "app" {
  for_each = toset(["app-1", "app-2"])

  subnet_id      = module.subnets.subnet_ids[each.value]
  route_table_id = aws_route_table.app.id
}

# Database subnet associations
resource "aws_route_table_association" "database" {
  for_each = toset(["db-1", "db-2"])

  subnet_id      = module.subnets.subnet_ids[each.value]
  route_table_id = aws_route_table.database.id
}
resource "aws_security_group" "alb" {
  name        = "three-tier-alb-sg"
  description = "Allow HTTP and HTTPS traffic to ALB"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "three-tier-alb-sg"
  }
}
resource "aws_security_group" "app" {
  name        = "three-tier-app-sg"
  description = "Allow application traffic only from ALB"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "Application traffic from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "three-tier-app-sg"
  }
}
resource "aws_security_group" "database" {
  name        = "three-tier-database-sg"
  description = "Allow MySQL traffic only from application tier"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "MySQL from application servers"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "three-tier-database-sg"
  }
}
resource "aws_lb_target_group" "app" {
  name     = "three-tier-app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.vpc.vpc_id

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "three-tier-app-tg"
  }
}
resource "aws_lb" "app" {
  name               = "three-tier-app-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]

  subnets = [
    module.subnets.subnet_ids["public-1"],
    module.subnets.subnet_ids["public-2"]
  ]

  tags = {
    Name = "three-tier-app-alb"
  }
}
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
resource "aws_iam_role" "ec2_ssm" {
  name = "three-tier-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_ssm" {
  name = "three-tier-ec2-ssm-profile"
  role = aws_iam_role.ec2_ssm.name
}

# 1. Find the latest official Ubuntu 24.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 2. Security group for Systems Manager endpoints
resource "aws_security_group" "ssm_endpoint" {
  name        = "three-tier-ssm-endpoint-sg"
  description = "Allow SSM HTTPS traffic from application servers"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "HTTPS from application servers"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "three-tier-ssm-endpoint-sg"
  }
}

# 3. Systems Manager VPC endpoints
resource "aws_vpc_endpoint" "ssm" {
  for_each = toset(["ssm", "ssmmessages", "ec2messages"])

  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.eu-north-1.${each.value}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    module.subnets.subnet_ids["app-1"]
  ]

  security_group_ids = [
    aws_security_group.ssm_endpoint.id
  ]

  tags = {
    Name = "three-tier-${each.value}-endpoint"
  }
}

# 4. Application server configuration
locals {
  app_servers = {
    app-1 = {
      subnet_id = module.subnets.subnet_ids["app-1"]
      name      = "three-tier-app-server-1"
    }
    app-2 = {
      subnet_id = module.subnets.subnet_ids["app-2"]
      name      = "three-tier-app-server-2"
    }
  }
}

# 5. Create both EC2 instances
resource "aws_instance" "app" {
  for_each = local.app_servers

  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = each.value.subnet_id
  vpc_security_group_ids = [aws_security_group.app.id]

  iam_instance_profile = aws_iam_instance_profile.ec2_ssm.name

  associate_public_ip_address = false

  user_data = <<-EOF
    #!/bin/bash
    set -eux

    mkdir -p /var/www/html

    cat > /var/www/html/index.html <<'HTML'
    <!DOCTYPE html>
    <html>
    <head><title>Three Tier Application</title></head>
    <body>
      <h1>Three Tier Terraform Application</h1>
      <p>Server: ${each.value.name}</p>
      <p>Ubuntu 24.04 LTS</p>
    </body>
    </html>
    HTML

    cat > /etc/systemd/system/three-tier-web.service <<'SERVICE'
    [Unit]
    Description=Three Tier Demo Web Server
    After=network.target

    [Service]
    Type=simple
    ExecStart=/usr/bin/python3 -m http.server 80 --directory /var/www/html
    Restart=always
    User=root

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable --now three-tier-web
  EOF

  tags = {
    Name = each.value.name
    Tier = "Application"
  }
}

# 6. Register both EC2 instances with the ALB target group
resource "aws_lb_target_group_attachment" "app" {
  for_each = aws_instance.app

  target_group_arn = aws_lb_target_group.app.arn
  target_id        = each.value.id
  port             = 80
}

# 7. Useful outputs
output "app_instance_ids" {
  value = {
    for name, instance in aws_instance.app :
    name => instance.id
  }
}

output "app_private_ips" {
  value = {
    for name, instance in aws_instance.app :
    name => instance.private_ip
  }
}

output "alb_dns_name" {
  value = aws_lb.app.dns_name
}
resource "aws_db_subnet_group" "main" {
  name = "three-tier-db-subnet-group"
  subnet_ids = [
    module.subnets.subnet_ids["db-1"],
    module.subnets.subnet_ids["db-2"]
  ]

  tags = {
    Name = "three-tier-db-subnet-group"
  }
}

resource "aws_db_instance" "mysql" {
  identifier = "three-tier-mysql"

  engine         = "mysql"
  engine_version = "8.4"
  instance_class = "db.t3.micro"

  allocated_storage     = 20
  max_allocated_storage = 20
  storage_type          = "gp3"

  db_name  = "appdb"
  username = "admin"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]

  publicly_accessible = false
  multi_az            = false

  backup_retention_period = 1
  skip_final_snapshot     = true
  deletion_protection     = false

  tags = {
    Name = "three-tier-mysql"
    Tier = "Database"
  }
}