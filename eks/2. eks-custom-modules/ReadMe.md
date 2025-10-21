# Requirements for creating an EKS cluster

**Step-01: VPC**
- The VPC must have a minimum of 2-4 subnets in different AZs. Recommendations is 2 public subnets and 2 private subnets.
- VPC has to be tagged

**Step-02: SUBNETS**
  - Subnets have to be tagged for alb
```hcl
      tags = {
           "Name"                       = "public-us-east-1a"
           "kubernetes.io/role/elb"     = "1"
           "kubernetes.io/cluster/demo" = "owned"
      }
 ```

- If the subnets will be used by the eks cluster only, then tag it as "owned" but if it will be shared by other resources, then tag it as "shared".
- VPC needs DNS host name support
- VPC needs DNS resolution

**Step-03: CLUSTER IAM ROLES**
- EKS  makes API calls to other aws services. So an IAM role with AmazonEKSClusterPolicy is created.
- The role needs to have the principal as eks.amazonaws.com service assume it.

```hcl
resource "aws_iam_role" "demo" {
   name = "eks-cluster-demo"

   assume_role_policy = <<POLICY
   {
   "Version": "2012-10-17",
    "Statement": [
        {
         "Effect": "Allow",
    "Principal": {
        "Service": "eks.amazonaws.com"
        },
    "Action": "sts:AssumeRole"
          }
        ]
       }
     POLICY
    }
 ```
- Note that this policy must be inline
- Two policies need to be attached to this role. The policies attached to the role MUST be an amazon managed policy and NOT a customer managed policy.
- IAM role for creating the cluster
```hcl
resource "aws_iam_role_policy_attachment" "demo-AmazonEKSClusterPolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.demo.name
  }

resource "aws_iam_role_policy_attachment" "main-cluster-AmazonEKSServicePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
  role       = aws_iam_role.demo.name
 }
 ```


**Step-04: NODE GROUP IAM ROLE**
- Iam role for creating nodes with permissions need to be created.
- the policies attached to the role MUST be amazon managed policies.
- The principal to assume the role must be ec2.amazonaws.com as a service.
- 4 policies must be attached to the role.
```hcl

resource "aws_iam_role" "nodes" {
name               = "eks-node-group-nodes"
assume_role_policy = data.aws_iam_policy_document.nodes.json
}

resource "aws_iam_role_policy_attachment" "nodes-AmazonEKSWorkerNodePolicy" {
policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
role       = aws_iam_role.nodes.name
}

resource "aws_iam_role_policy_attachment" "nodes-AmazonEKS_CNI_Policy" {
policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
role       = aws_iam_role.nodes.name
}

resource "aws_iam_role_policy_attachment" "nodes-AmazonEC2ContainerRegistryReadOnly" {
policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
role       = aws_iam_role.nodes.name
}

resource "aws_iam_role_policy_attachment" "main-node-AmazonEC2FullAccess" {
policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
role       = aws_iam_role.nodes.name
}
```

- Within the node group definition, you can specify the scaling-config by setting the max number of nodes
- In this configuration, you will also specify the subnets where the node groups will be placed.
- Identity creating the cluster will be the identity in the config map for authentication and authorization

**Step-05: IAM OIDC provider** 

-To manage permissions for your applications that you deploy in Kubernetes. You can either attach policies to Kubernetes nodes directly.
- In that case, every pod will get the same access to AWS resources. Or you can create OpenID connect provider, which will allow granting
- IAM permissions based on the service account used by the pod.
```hcl
data "tls_certificate" "eks" {
  url = aws_eks_cluster.demo.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.demo.identity[0].oidc[0].issuer
}
```

You can test the OIDC  using the code below.
```hcl
data "aws_iam_policy_document" "test_oidc_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.eks.url, "https://", "")}:sub"
      values   = ["system:serviceaccount:default:aws-test"]
    }

    principals {
      identifiers = [aws_iam_openid_connect_provider.eks.arn]
      type        = "Federated"
    }
  }
}

resource "aws_iam_role" "test_oidc" {
  assume_role_policy = data.aws_iam_policy_document.test_oidc_assume_role_policy.json
  name               = "test-oidc"
}

resource "aws_iam_policy" "test-policy" {
  name = "test-policy"

  policy = jsonencode({
    Statement = [{
      Action = [
        "s3:ListAllMyBuckets",
        "s3:GetBucketLocation"
      ]
      Effect   = "Allow"
      Resource = "arn:aws:s3:::*"
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "test_attach" {
  role       = aws_iam_role.test_oidc.name
  policy_arn = aws_iam_policy.test-policy.arn
}

output "test_policy_arn" {
  value = aws_iam_role.test_oidc.arn
}
```

After creating the cluster, you can update the kube-config file to log into your cluster by running the command;
```
aws eks update-kubeconfig --region <your-region> --name <cluster-name>
```
