resource "aws_security_group" "neptune_sg" {
  name        = "${var.rag_name_prefix}-neptune-sg"
  description = "Allow HTTPS 8182 to Neptune"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "Neptune HTTPS"
    from_port   = 8182
    to_port     = 8182
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_for_sg]
  }

  egress {
    description      = "All egress"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "${var.rag_name_prefix}-neptune-sg"
  }
}

resource "aws_neptune_subnet_group" "graph_db" {
  name       = "${var.rag_name_prefix}-neptune-subnets"
  subnet_ids = [local.primary_subnet_id, local.secondary_subnet_id]

  tags = {
    Name = "${var.rag_name_prefix}-neptune-subnets"
  }
}

resource "aws_neptune_parameter_group" "graph_db" {
  name   = "${var.rag_name_prefix}-neptune-pg"
  family = "neptune1.4"

  tags = {
    Name = "${var.rag_name_prefix}-neptune-pg"
  }
}

resource "aws_neptune_cluster_parameter_group" "graph_db" {
  name   = "${var.rag_name_prefix}-neptune-cluster-pg"
  family = "neptune1.4"

  tags = {
    Name = "${var.rag_name_prefix}-neptune-cluster-pg"
  }
}

resource "aws_neptune_cluster" "graph_db" {
  cluster_identifier                   = "${var.rag_name_prefix}-neptune-cluster"
  neptune_subnet_group_name            = aws_neptune_subnet_group.graph_db.name
  vpc_security_group_ids               = [aws_security_group.neptune_sg.id]
  iam_database_authentication_enabled  = true
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.graph_db.name

  backup_retention_period      = 1
  preferred_backup_window      = "05:00-07:00"
  preferred_maintenance_window = "sun:09:00-sun:10:00"
  deletion_protection          = false
  apply_immediately            = true
  skip_final_snapshot          = true

  tags = {
    Name = "${var.rag_name_prefix}-neptune-cluster"
  }
}

resource "aws_neptune_cluster_instance" "writer" {
  identifier                   = "${var.rag_name_prefix}-neptune-writer-1"
  cluster_identifier           = aws_neptune_cluster.graph_db.id
  instance_class               = var.neptune_instance_class
  engine                       = "neptune"
  apply_immediately            = true
  promotion_tier               = 1
  neptune_parameter_group_name = aws_neptune_parameter_group.graph_db.name
  skip_final_snapshot          = true

  tags = {
    Name = "${var.rag_name_prefix}-neptune-writer-1"
  }
}
