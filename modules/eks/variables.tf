variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.37"
}

variable "private_subnet_ids" {
  description = "Private subnets for EKS and worker nodes"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "At least two private subnets are required."
  }
}

variable "instance_types" {
  description = "EC2 instance types for managed worker nodes"
  type        = list(string)
  default     = ["t3.small"]
}

variable "desired_size" {
  description = "Desired worker node count"
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum worker node count"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum worker node count"
  type        = number
  default     = 3
}

variable "allowed_cidr" {
  description = "Administrator public IPv4 address in CIDR format"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.allowed_cidr)) &&
      endswith(var.allowed_cidr, "/32")
    )
    error_message = "Provide a single IPv4 address with a /32 prefix."
  }
}
