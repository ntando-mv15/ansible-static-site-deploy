resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr # 10.0.0.0/16
  enable_dns_hostnames = true         # allows EC2s to get DNS names

  tags = {
    Name = "vpc-ansible-lab"
  }
}

# ── Subnet (same concept as Azure Subnet) ───────────────────

resource "aws_subnet" "main" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr      # 10.0.1.0/24
  availability_zone       = "${var.aws_region}a" # e.g. us-east-1a
  map_public_ip_on_launch = true                 # automatically gives EC2s a public IP

  tags = {
    Name = "snet-ansible-lab"
  }
}

# ── Internet Gateway ─────────────────────────────────────────

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "igw-ansible-lab"
  }
}

# ── Route Table ──────────────────────────────────────────────

resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"                  # all internet traffic
    gateway_id = aws_internet_gateway.main.id # goes through the internet gateway
  }

  tags = {
    Name = "rt-ansible-lab"
  }
}

# ── Associate Route Table with Subnet ────────────────────────

resource "aws_route_table_association" "main" {
  subnet_id      = aws_subnet.main.id
  route_table_id = aws_route_table.main.id
}

# ── Security Group (equivalent to Azure NSG) ─────────────────

resource "aws_security_group" "main" {
  name        = "web-sg"
  description = "Allow SSH and HTTP inbound traffic"
  vpc_id      = aws_vpc.main.id

  # Allow SSH inbound (port 22)
  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # allow from any IP (restrict in production!)
  }

  # Allow HTTP inbound (port 80)
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic (AWS blocks this by default unlike Azure)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # -1 means all protocols
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "sg-ansible-lab"
  }
}


# ── EC2 Instances  ────────────

resource "aws_instance" "main" {
  count = length(var.vm_roles) # creates 4 EC2 instances

  ami                    = var.ubuntu_ami    # Ubuntu 22.04 LTS AMI
  instance_type          = var.instance_type # t2.micro (free tier eligible)
  subnet_id              = aws_subnet.main.id
  vpc_security_group_ids = [aws_security_group.main.id]
  key_name               = var.key_pair_name # injects your SSH public key

  tags = {
    Name = "vm-${var.vm_roles[count.index]}" # e.g. vm-web1, vm-db1
    Role = var.vm_roles[count.index]
  }
}
