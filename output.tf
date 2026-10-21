output "vpc_id" { value = aws_vpc.securebank_vpc.id }
output "frontend_instance_id" { value = aws_instance.securebank_web_server_frontend.id }
output "backend_instance_id" { value = aws_instance.securebank_web_server_backend.id }
output "database_instance_id" { value = aws_instance.securebank_db_server.id }
