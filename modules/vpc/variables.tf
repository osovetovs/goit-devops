variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "vpc_cidr_block" {
  description = "IPv4 CIDR block assigned to the VPC"
  type        = string
}

variable "public_subnets" {
  description = "CIDR blocks for public subnets"
  type        = list(string)

  validation {
    condition     = length(var.public_subnets) == 3
    error_message = "Exactly three public subnets are required."
  }
}

variable "private_subnets" {
  description = "CIDR blocks for private subnets"
  type        = list(string)

  validation {
    condition     = length(var.private_subnets) == 3
    error_message = "Exactly three private subnets are required."
  }
}

variable "availability_zones" {
  description = "Availability zones used for subnet distribution"
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 3 && length(distinct(var.availability_zones)) == 3
    error_message = "Three distinct availability zones are required."
  }
}
