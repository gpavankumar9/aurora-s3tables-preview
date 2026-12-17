provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "poc"
      ManagedBy   = "Terraform"
      Purpose     = "Aurora-S3-Tables-preview-evaluation"
    }
  }
}
data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
