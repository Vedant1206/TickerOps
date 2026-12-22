variable "aws_alb_dns" {
  description = "AWS ALB DNS name (terraform -chdir=envs/dev output -raw alb_dns_name)"
  type        = string
  default     = null # empty when AWS is down
}