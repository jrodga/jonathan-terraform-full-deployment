
# App Security Group (PUBLIC)
# Allows:
# - HTTP (80) from the internet
# - SSH (22) for debugging


resource "aws_security_group" "app_sg" {
  name   = "tech516-jonathan-app-sg"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tech516-jonathan-app-sg"
  }
}


# DB Security Group (PRIVATE)
# Only allows MongoDB traffic from the app


resource "aws_security_group" "db_sg" {
  name   = "tech516-jonathan-db-sg"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tech516-jonathan-db-sg"
  }
}
