# Create EKS Cluster
resource "aws_eks_cluster" "demo" {
  name     = var.name
  role_arn = data.aws_iam_role.eks.name


  vpc_config {
    endpoint_private_access = true
    subnet_ids = data.aws_subnets.private.ids
  }
}
























