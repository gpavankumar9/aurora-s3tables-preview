resource "aws_rds_cluster_parameter_group" "poc" {
  name        = "${var.project_name}-cluster-pg"
  family      = "aurora-postgresql17"
  description = "Aurora PostgreSQL parameters for S3 Tables preview"
  parameter {
    name         = "rds.logical_replication"
    value        = "1"
    apply_method = "pending-reboot"
  }
  parameter {
    name         = "aurora.enhanced_logical_replication"
    value        = "1"
    apply_method = "pending-reboot"
  }
  parameter {
    name         = "aurora.logical_replication_backup"
    value        = "0"
    apply_method = "pending-reboot"
  }
  parameter {
    name         = "aurora.logical_replication_globaldb"
    value        = "0"
    apply_method = "pending-reboot"
  }
  tags = { Name = "${var.project_name}-cluster-pg" }
}
resource "aws_rds_cluster" "source" {
  cluster_identifier              = "${var.project_name}-source"
  engine                          = "aurora-postgresql"
  engine_version                  = var.aurora_engine_version
  database_name                   = var.db_name
  master_username                 = var.db_username
  manage_master_user_password     = true
  db_subnet_group_name            = aws_db_subnet_group.poc.name
  vpc_security_group_ids          = [aws_security_group.aurora.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.poc.name
  storage_encrypted               = true
  backup_retention_period         = 1
  deletion_protection             = false
  skip_final_snapshot             = true
  publicly_accessible             = true
  enabled_cloudwatch_logs_exports = ["postgresql"]
  tags                            = { Name = "${var.project_name}-source" }
  depends_on                      = [terraform_data.account_guard, aws_route_table_association.public]
}
resource "aws_rds_cluster_instance" "writer" {
  identifier          = "${var.project_name}-writer-1"
  cluster_identifier  = aws_rds_cluster.source.id
  instance_class      = var.db_instance_class
  engine              = aws_rds_cluster.source.engine
  engine_version      = aws_rds_cluster.source.engine_version
  publicly_accessible = true
  tags                = { Name = "${var.project_name}-writer-1" }
}
