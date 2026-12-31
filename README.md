# Cloud Monitoring Dashboard on AWS using Terraform

Infrastructure as Code project that provisions an Ubuntu web server on AWS and monitors it with a CloudWatch dashboard, alarms and email alerts.

## Architecture

```
Terraform → EC2 (Ubuntu 24.04 + Nginx + CloudWatch Agent)
                      ↓ metrics
            CloudWatch Dashboard → Alarms → SNS → Email
```

## Tools and Services

Terraform, AWS EC2, IAM, CloudWatch, SNS, Systems Manager (Session Manager), Nginx, Ubuntu (WSL), VS Code

## Features

- EC2 server configured automatically using `user_data`
- Dashboard for CPU, memory, disk, network in/out and status checks
- Alarms for CPU (> 70%), memory (> 80%), disk (> 80%) and failed status checks
- Email notifications for ALARM and OK states
- Server access through Session Manager (no SSH port or key pair)

## Project Structure

```
.
├── providers.tf
├── variables.tf
├── main.tf          # EC2, security group, IAM
├── monitoring.tf    # SNS, alarms, dashboard
├── outputs.tf
├── userdata.sh      # Nginx and CloudWatch Agent setup
└── README.md
```

## Prerequisites

- AWS account
- Terraform 1.5 or later
- AWS CLI, configured with `aws configure`

## How to Run

1. Clone the repository:

```bash
git clone https://github.com/mahesh102005/cloud-monitoring-dashboard.git
cd cloud-monitoring-dashboard
```

2. Create `terraform.tfvars`:

```hcl
alert_email = "your-email@example.com"
```

3. Deploy:

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

4. Confirm the SNS subscription from your email.
5. Open `website_url` and `dashboard_url` from the Terraform outputs.

## Test the Alarm

Connect to the instance using Session Manager and run:

```bash
stress-ng --cpu 2 --timeout 600s
```

The CPU alarm changes to **In alarm**, sends an email, and returns to **OK** after the test ends.

## Screenshots

| Dashboard | CPU Alarm | Email Alert |
|---|---|---|
| ![Dashboard](screenshots/dashboard.png) | ![Alarm](screenshots/alarm.png) | ![Email](screenshots/email.png) |

## Clean Up

```bash
terraform destroy
```

## Author

**Mahesh** · [GitHub](https://github.com/mahesh102005) · [Website](https://mwpf.in)
