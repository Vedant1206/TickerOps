# TickerOps

## Architecture

![TickerOps AWS architecture](diagrams/tickerops-architecture.drawio.svg)

- **Inbound (solid arrows):** Internet → Internet Gateway → ALB on port 80 (public subnets, ca-central-1a/1b) → Fargate tasks on port 8000 (private subnets).
- **Outbound (dashed arrows):** Fargate tasks → NAT gateway → Internet Gateway, used to pull images from ECR and send logs and metrics to CloudWatch. Nothing on the internet can start a connection to the tasks.
