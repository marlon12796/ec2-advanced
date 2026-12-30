# EC2 + VPC Monitored Web App — A Full Cloud Network on Native AWS

- **Level:** Advanced
- **Cloud:** AWS
- **Domain:** Compute
- **Technologies:** EC2, VPC, ALB, Auto Scaling, CloudWatch, SNS, CloudTrail, IAM, SSM, GitHub Actions
- **Estimated Time:** 3–4 hours
- **Estimated Cost:** Hourly (cleanup required)
- **Deployment Type:** Console + CLI

## What You'll Build

You will deploy a simple Python Flask web app onto Amazon EC2 instances inside a custom VPC, put an Application Load Balancer (ALB) in front of them, scale them with an Auto Scaling Group (ASG), and wrap the whole thing in observability: CloudWatch metrics/alarms/dashboards, SNS email alerts, and a CloudTrail audit trail of every API call in the account. Finally, you'll wire up a GitHub Actions workflow that deploys new code with zero SSH.

This is the "native AWS" half of a pair. The companion project, [serverless-monitored-webapp](https://github.com/cloud-prakhar/cloud-projects/blob/main/projects/intermediate/aws/aws-serverless-monitored-webapp/README.md), runs the same application with API Gateway + Lambda so you can compare the two architectures service-for-service.

## Architecture

See the full architecture diagram in [architecture.md](./architecture.md).

## Logging operations

See [EC2 logging and retention](./docs/logging.md) for log destinations, retention, deployment, and verification steps.

## What You Will Learn

- How to design a VPC with public and private subnets, an Internet Gateway, and a NAT Gateway
- Why the web tier lives in private subnets while only the ALB is internet-facing
- How to bootstrap an instance automatically with a `user-data` script and run the app as a `systemd` service
- How an Auto Scaling Group keeps $N$ healthy instances and replaces failures
- How the ALB health-checks instances and load-balances traffic across AZs
- How to collect CPU (built-in) and memory/disk (CloudWatch agent) metrics
- How to alarm on high CPU and get an SNS email — and trigger scaling from the same signal
- How CloudTrail records who did what, when, and from where
- How to automate the entire monitoring stack with Boto3
- How to ship code with a **GitHub Actions → OIDC → SSM** pipeline (no keys, no SSH) — where OIDC (OpenID Connect) lets GitHub authenticate to AWS with short-lived tokens instead of stored keys
