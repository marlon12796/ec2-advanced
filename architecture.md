# Architecture Diagram

```mermaid
flowchart TD
    User["Internet User<br/>(browser)"]

    subgraph AWS["Your AWS Account — us-east-1"]
      subgraph VPC["VPC 10.0.0.0/16"]
        IGW["Internet Gateway"]
        subgraph PUB["Public Subnets (AZ a + AZ b)"]
          ALB["Application Load Balancer<br/>internet-facing · port 80<br/>health check: /health"]
          NAT["NAT Gateway"]
        end
        subgraph PRIV["Private Subnets (AZ a + AZ b)"]
          subgraph ASG["Auto Scaling Group (1–4 instances)"]
            E1["EC2 t3.micro<br/>gunicorn :5000<br/>Flask app + CW agent"]
            E2["EC2 t3.micro<br/>gunicorn :5000<br/>Flask app + CW agent"]
          end
        end
      end

      CW["CloudWatch<br/>metrics · alarms · dashboard · logs"]
      SNS["SNS topic<br/>webapp-alerts → your email"]
      CT["CloudTrail<br/>account-wide API audit → S3"]
    end

    User -->|HTTP :80| IGW --> ALB
    ALB -->|:5000| E1
    ALB -->|:5000| E2
    E1 -.->|outbound updates| NAT --> IGW
    E2 -.-> NAT
    E1 -->|CPU / mem / logs| CW
    E2 --> CW
    CW -->|high-CPU alarm| SNS
    CW -->|scaling policy| ASG
    SNS -->|email| User
    CT -.->|records every API call| AWS
```
