output "endpoint" {
  value = aws_db_instance.main.endpoint
}

output "aurora_endpoint" {
  value = aws_rds_cluster.aurora.endpoint
}