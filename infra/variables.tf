variable "aws_region" {
  description = "AWS region for this lab"
  type        = string
  default     = "us-west-2"

  validation {
    condition     = var.aws_region == "us-west-2"
    error_message = "This lab must be deployed in us-west-2."
  }
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment for this single-state lab"
  type        = string

  validation {
    condition     = var.environment == "dev"
    error_message = "This backend is reserved for the dev environment."
  }
}

variable "instance_type" {
  description = "EC2 instance type (x86_64)"
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "Name tag of the EC2 instance"
  type        = string
}
