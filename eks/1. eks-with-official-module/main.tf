provider "aws" {
  region = "us-west-1"
}

terraform {
  backend "s3" {}
}

data "aws_eks_cluster" "cluster" {
  name = module.eks.cluster_id
}

data "aws_eks_cluster_auth" "cluster" {
  name = module.eks.cluster_id
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.cluster.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority.0.data)
  token                  = data.aws_eks_cluster_auth.cluster.token
  load_config_file       = false
  #version                = "2.8.0"
}

module "eks" {
  source          = "terraform-aws-modules/eks/aws"
  cluster_name    = "my-eks"
  cluster_version = "1.21"
  subnet_ids         = ["subnet-4cc7422a", "subnet-074b9d5d"]
  vpc_id          = "vpc-b1448fd7"

  self_managed_node_groups = {
    development = {
      subnets          = ["subnet-074b9d5d"]
      desired_capacity = 1
      max_capacity     = 10
      min_capacity     = 1

      instance_type = "t2.small"
      k8s_labels = {
        Environment = "dev"
      }
    }
    production = {
      subnets          = ["subnet-4cc7422a"]
      desired_capacity = 1
      max_capacity     = 10
      min_capacity     = 1

      instance_type = "t2.small"
      k8s_labels = {
        Environment = "prod"
      }
    }
  }

}
# Run the below command to get the kube config file
#aws eks --region us-west-1 update-kubeconfig --name my-eks
