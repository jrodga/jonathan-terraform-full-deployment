# we lelect the provider
provider "aws" {
    # we choose the region 
  region = "eu-west-1"
}

# we choose in ths case the default vpc 
data "aws_vpc" "default" {
  default = true
}
# bcz we want to deploy acrross ability zones, we create two one provate and one public

data "aws_subnet" "public_subnet" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = "eu-west-1a"
  default_for_az    = true
}

data "aws_subnet" "private_subnet" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = "eu-west-1b"
  default_for_az    = true
}

# create first the db instance bcz for the app user date we need the ip address

resource "aws_instance" "db_instance" {
  ami           = var.db_ami_id
  instance_type = "t3.micro"
 # The app instance is placed in a private subnet
 # no conection to internet
  subnet_id              = data.aws_subnet.private_subnet.id
  vpc_security_group_ids = [aws_security_group.db_sg.id]

  associate_public_ip_address = false

  tags = {
    Name = "tech516-jonathan-db-instance"
  }
}

# App Instance (PUBLIC)

resource "aws_instance" "app_instance" {
  ami           = var.app_ami_id
  instance_type = "t3.micro"

  # The app instance is placed in a public subnet
  # so it can be accessed from the internet (HTTP traffic).
  subnet_id = data.aws_subnet.public_subnet.id

  # Attach the application security group
  # This SG allows:
  # - Port 80 from the internet (users accessing the app)
  # - Port 22 for SSH access (admin/debugging)
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  # SSH key pair used to connect to the app instance
  key_name = var.app_key_pair

  # User data is a script that runs ONCE when the EC2 instance boots
  #
  # We use templatefile() instead of inline scripts because:
  # - It keeps Terraform files clean and readable
  # - It allows us to inject dynamic values (like the DB private IP)
  # - It separates infrastructure code from configuration scripts
  #
  # The app_user_data.sh file contains a placeholder (${db_ip})
  # Terraform replaces this placeholder with the actual private IP
  # of the database instance BEFORE sending the script to AWS.
  #
  # This allows the app to know where the database is,
  # without hardcoding IP addresses.
  user_data = templatefile("${path.module}/app_user_data.sh", {
    db_ip = aws_instance.db_instance.private_ip
  })

  # Explicit dependency:
  # The database must be created FIRST so that:
  # - Its private IP exists
  # - Terraform can inject that IP into the user data script
  depends_on = [aws_instance.db_instance]

  tags = {
    Name = "tech516-jonathan-app-instance"
  }
}