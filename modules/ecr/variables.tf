variable "ecr_name" {
  description = "Name of the private ECR repository"
  type        = string

  validation {
    condition     = length(var.ecr_name) >= 2 && length(var.ecr_name) <= 256
    error_message = "Repository name must contain between 2 and 256 characters."
  }
}

variable "scan_on_push" {
  description = "Enable automatic image scanning on push"
  type        = bool
  default     = true
}
