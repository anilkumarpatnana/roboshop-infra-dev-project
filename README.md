# RoboShop AWS Infrastructure (`roboshop-infra-dev-project`)

Modular Terraform infrastructure for deploying the **RoboShop** microservices application on AWS (`us-east-1`). The project is organized into numbered execution layers (`00-vpc` through `100-cdn`) to enforce proper dependency order during provisioning and teardown, with cross-stack outputs shared via **AWS SSM Parameter Store**.

## Architecture

![RoboShop AWS Architecture](architecture.jpeg)

Traffic flows from users through **Route 53** and **CloudFront CDN** to an internet-facing **Frontend ALB** (with ACM SSL), forwarding requests to the **Frontend** EC2 tier in the public subnet. Internal API calls route through an internal **Backend ALB** to five microservices (**Catalogue**, **User**, **Cart**, **Shipping**, and **Payment**) running in private subnets, which connect to **MongoDB**, **Redis**, **MySQL**, and **RabbitMQ** in dedicated database subnets.

### Network & Service Layout
* **Public Subnets:** Internet Gateway (IGW), NAT Gateway, Bastion host, Frontend ALB, and Frontend Auto Scaling Group
* **Private Subnets:** Internal Backend ALB and backend microservices (`catalogue`, `user`, `cart`, `shipping`, `payment`)
* **Database Subnets:** Data and messaging tier
  * **MongoDB** (`27017`) — used by `catalogue` and `user`
  * **Redis** (`6379`) — used by `user` and `cart`
  * **MySQL** (`3306`) — used by `shipping`
  * **RabbitMQ** (`5672`) — used by `payment`

---

## Project Structure & Execution Order

Each folder is an independent Terraform root module. Provision them in ascending numeric order (`00` → `100`) and destroy them in reverse order (`100` → `00`):

| Order | Directory | Purpose |
| :--- | :--- | :--- |
| 1 | `00-vpc/` | Custom VPC, public/private/database subnets across AZs, IGW, NAT Gateway, and route tables |
| 2 | `10-sg/` | Security groups for Bastion, ALBs, frontend, backend services, and databases |
| 3 | `20-sg-rules/` | Ingress/egress security group rules (including CloudFront prefix list/CDN access rules) |
| 4 | `30-bastion/` | Bastion host EC2 instance in the public subnet for administrative access |
| 5 | `40-databases/` | EC2 instances for MongoDB, Redis, MySQL, and RabbitMQ in the DB subnets |
| 6 | `50-acm/` | AWS Certificate Manager (ACM) SSL/TLS certificates for custom domains |
| 7 | `60-backend-alb/` | Internal Application Load Balancer (`*.backend-alb-dev.anilkumarpatnana.online`) |
| 8 | `70-frontend-alb/` | Internet-facing Application Load Balancer with HTTPS listener |
| 9 | `80-backend/` | Backend microservices (`catalogue`, `user`, `cart`, `shipping`, `payment`) with Auto Scaling Groups and ALB listener rules |
| 10 | `90-frontend/` | Frontend Nginx tier with Auto Scaling Group, ALB integration, and CDN origin config |
| 11 | `100-cdn/` | AWS CloudFront CDN distribution (`roboshop-dev-cdn.anilkumarpatnana.online`) with custom domain and geo-restriction |

---

## Prerequisites

* [Terraform](https://developer.hashicorp.com/terraform/downloads)
* AWS CLI configured with appropriate IAM permissions (`us-east-1`)
* A hosted zone in **Route 53** (`anilkumarpatnana.online`)
* S3 backend / DynamoDB table (if using remote Terraform state)
<img width="1344" height="756" alt="image" src="https://github.com/user-attachments/assets/80efb4cc-c70d-4f4e-b0c8-8c8a5c4eff94" />
