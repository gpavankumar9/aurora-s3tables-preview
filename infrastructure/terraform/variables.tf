variable "project_name" {
  type    = string
  default = "aurora-s3t-poc"
}
variable "aws_region" {
  description = "Aurora and S3 Tables must be in the same Region."
  type        = string
  default     = "ap-south-2"
}
variable "aws_profile" {
  type    = string
  default = "default"
}
variable "expected_account_id" {
  description = "12-digit AWS account ID Terraform must target."
  type        = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.expected_account_id))
    error_message = "Set expected_account_id to the 12-digit AWS account ID you intend to use."
  }
}
variable "db_name" {
  type    = string
  default = "bankingpoc"
}
variable "db_username" {
  type    = string
  default = "pocadmin"
}
variable "aurora_engine_version" {
  description = "Must be available in ap-south-2 and supported by the preview integration."
  type        = string
  default     = "17.4"
}
variable "db_instance_class" {
  description = "Confirm availability and regional price before apply."
  type        = string
  default     = "db.t4g.medium"
}
variable "my_ip_cidr" {
  description = "Your current public IPv4 address as a /32 CIDR. Never use 0.0.0.0/0."
  type        = string
  validation {
    condition     = can(cidrhost(var.my_ip_cidr, 0)) && endswith(var.my_ip_cidr, "/32")
    error_message = "Use your public IPv4 address with a /32 mask."
  }
}
