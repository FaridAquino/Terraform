variable "acces_key" {
  description = "The access key for AWS"
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "The secret key for AWS"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "The AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}