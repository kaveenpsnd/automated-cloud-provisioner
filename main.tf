provider "aws" {
  region = "us-east-1" 
}

# NEW: Uploading your public key to AWS
resource "aws_key_pair" "deployer" {
  key_name   = "devops-key"
  public_key = file("devops-key.pub") # Points to the file you just created
}

# NEW: Creating the Firewall (Security Group)
resource "aws_security_group" "monitoring_sg" {
  name        = "monitoring_sg"
  description = "Allow SSH and Web traffic"

  # Allow SSH (Port 22)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  # Allow Grafana (Port 3000)
  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow Prometheus (Port 9090)
  ingress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic (so the server can download Docker later)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# UPDATED: The Server resource now attaches the Key and Security Group
resource "aws_instance" "monitoring_server" {
  ami             = "ami-080e1f13689e07408" 
  instance_type   = "t3.micro"              
  
  # Attaching the Key and Security Group defined above
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.monitoring_sg.id]

  tags = {
    Name = "DevOps-Monitoring-Node"
  }
}

# NEW: Tells Terraform to print the public IP address after it builds the server
output "instance_public_ip" {
  value = aws_instance.monitoring_server.public_ip
}