# Deploying the Sparta App with Terraform 

This project demonstrates how to deploy the **Sparta application** on AWS using **Terraform**.




##  Architecture Overview

We deploy **two EC2 instances** using the **default VPC**:

- **Application EC2**
  - Public subnet
  - Public IP address
  - Accessible via browser (port 80)
- **Database EC2**
  - Private subnet
  - No public IP
  - Only accessible from the application

The instances are deployed in **different Availability Zones** to improve resilience.


![img](<images/Screenshot 2026-01-15 at 21.06.48.png>)
---

## 📁 Project Structure

terraform-sparta-app-deployment/

├── main.tf<br>
├── security_groups.tf<br>
├── variables.tf<br>
├── terraform.tfvars<br>
├── app_user_data.sh<br>
├── .gitignore<br>
└── README.md<br>


### File responsibilities

| File | Purpose |
|----|----|
| `main.tf` | Defines EC2 instances and networking logic |
| `security_groups.tf` | Controls inbound and outbound access |
| `variables.tf` | Declares configurable variables |
| `terraform.tfvars` | Stores environment-specific values |
| `app_user_data.sh` | Boot-time configuration script |
| `.gitignore` | Prevents sensitive files from being committed |
| `README.md` | Project documentation |


## Security Design

### Application Security Group
Allows:
- HTTP (port 80) from the internet
- SSH (port 22) for administration

### Database Security Group
Allows:
- MongoDB (port 27017)
- Access **only from the application security group**

The database has **no internet access**.

![img](images/security-groups.png)
---

##  User Data – Application Startup Logic

The application EC2 instance uses **user data**, which is a script that runs **once on first boot**.

The script:
1. Waits for the instance to initialise
2. Navigates to the application directory
3. Injects the database private IP
4. Installs dependencies
5. Seeds the database
6. Starts the app using PM2

### `app_user_data.sh`

```bash
#!/bin/bash

sleep 20

cd /home/ubuntu
cd nodejs2-sparta-test-app-2025/app

export DB_HOST=mongodb://${db_ip}:27017/posts

sudo npm install
node seeds/seed.js
pm2 start app.js
```

##
### How Terraform Connects the App to the Database

Terraform dynamically injects the database private IP into the user data script using:
```hcl
user_data = templatefile("${path.module}/app_user_data.sh", {
  db_ip = aws_instance.db_instance.private_ip
})
```
This means:

- Terraform reads the script file

- Replaces ${db_ip} with the real private IP of the DB

- Sends the completed script to AWS

- AWS executes it during EC2 startup

- This avoids hardcoding IP addresses and ensures correct resource wiring.

##
### Variables and `terraform.tfvars`

**`variables.tf`**

Declares values that may change between environments:

- AMI IDs

- SSH key pair name

`terraform.tfvars`

Supplies real values for the current environment:

```hcl
app_key_pair = "tech518-jonathan-key-pair"
app_ami_id   = "ami-0246312b3fe1e4ce6"
db_ami_id    = "ami-07753428b0d7737fb"

```

This separation:

- Improves reusability

- Keeps configuration clean

- Prevents hardcoding sensitive values

##
### Files Ignored by Git

Sensitive and local-only files are excluded using `.gitignore`:

- Terraform state files

- Provider cache

- Variable files

- SSH keys

- Editor metadata

This protects infrastructure details and credentials.

##
### How to Deploy
1. Initialise Terraform
```bash
terraform init
```
2. Validate the configuration
```bash
terraform validate
```
3. Review the deployment plan
```bash
terraform plan
```
4. Deploy the infrastructure
```bash
terraform apply
```

Type `yes`when prompted.
##
### Verifying the Deployment

#### Application

- Go to the AWS EC2 Console

- Copy the public IPv4 address

- Paste it into a browser

- The application should load

#### Database

- No public IP address

- Not accessible from the internet

- Only reachable from the application instance