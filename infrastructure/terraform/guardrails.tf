resource "terraform_data" "account_guard" {
  input = data.aws_caller_identity.current.account_id
  lifecycle {
    precondition {
      condition     = var.expected_account_id == "" || data.aws_caller_identity.current.account_id == var.expected_account_id
      error_message = "Wrong AWS account. Expected ${var.expected_account_id}, got ${data.aws_caller_identity.current.account_id}. Refusing to continue."
    }
    precondition {
      condition     = var.aws_region == "ap-south-2"
      error_message = "This POC is pinned to ap-south-2. Change deliberately if the experiment region changes."
    }
  }
}
