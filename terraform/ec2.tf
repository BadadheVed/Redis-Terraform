resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public[0].id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  key_name               = var.key_name != "" ? var.key_name : null

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y redis6
              
              # Set Redis connection details as environment variables
              echo "export REDIS_HOST=${aws_elasticache_cluster.redis.cache_nodes[0].address}" >> /etc/environment
              echo "export REDIS_PORT=${aws_elasticache_cluster.redis.cache_nodes[0].port}" >> /etc/environment
              echo "export REDIS_URL=redis://${aws_elasticache_cluster.redis.cache_nodes[0].address}:${aws_elasticache_cluster.redis.cache_nodes[0].port}" >> /etc/environment
              
              # Test Redis connection
              redis-cli -h ${aws_elasticache_cluster.redis.cache_nodes[0].address} -p ${aws_elasticache_cluster.redis.cache_nodes[0].port} ping
              EOF

  tags = {
    Name = "${var.project_name}-app-server"
  }
}
