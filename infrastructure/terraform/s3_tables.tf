resource "aws_s3tables_table_bucket" "target" {
  name          = "${var.project_name}-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}
data "aws_iam_policy_document" "aurora_s3tables" {
  statement {
    sid    = "AuroraIntegrationBucketAccess"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["export.rds.amazonaws.com"]
    }
    actions = [
      "s3tables:GetTableBucket",
      "s3tables:CreateNamespace",
      "s3tables:GetNamespace",
      "s3tables:ListNamespaces",
      "s3tables:DeleteNamespace",
      "s3tables:CreateTable",
      "s3tables:ListTables"
    ]
    resources = [aws_s3tables_table_bucket.target.arn]
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_rds_cluster.source.arn]
    }
  }
  statement {
    sid    = "AuroraIntegrationTableAccess"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["export.rds.amazonaws.com"]
    }
    actions = [
      "s3tables:GetTable",
      "s3tables:GetTableMetadataLocation",
      "s3tables:GetTableData",
      "s3tables:PutTableData",
      "s3tables:UpdateTableMetadataLocation",
      "s3tables:DeleteTable",
      "s3tables:RenameTable"
    ]
    resources = ["${aws_s3tables_table_bucket.target.arn}/table/*"]
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_rds_cluster.source.arn]
    }
  }
}
resource "aws_s3tables_table_bucket_policy" "target" {
  table_bucket_arn = aws_s3tables_table_bucket.target.arn
  resource_policy  = data.aws_iam_policy_document.aurora_s3tables.json
}
