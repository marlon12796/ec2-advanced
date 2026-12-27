# 1. EC2 Instance Role (SSM + CloudWatch Agent)
resource "aws_iam_role" "ec2" {
  name               = "${var.name_prefix}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
  tags = {
    Name = "${var.name_prefix}-ec2-role"
  }
}
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_cw_agent" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}
resource "aws_iam_instance_profile" "ec2" {
  name = "${var.name_prefix}-ec2-profile"
  role = aws_iam_role.ec2.name
}

# # 2. GitHub Actions OIDC Deploy Role (created when github_repo is provided)
# resource "aws_iam_openid_connect_provider" "github" {
#   count = var.github_repo != "" ? 1 : 0

#   url             = "https://token.actions.githubusercontent.com"
#   client_id_list  = ["sts.amazonaws.com"]
#   thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
# }

# resource "aws_iam_role" "github_deploy" {
#   count = var.github_repo != "" ? 1 : 0

#   name = "${var.name_prefix}-github-deploy-role"

#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Allow"
#         Principal = {
#           Federated = aws_iam_openid_connect_provider.github[0].arn
#         }
#         Action = "sts:AssumeRoleWithWebIdentity"
#         Condition = {
#           StringEquals = {
#             "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
#           }
#           StringLike = {
#             "token.actions.githubusercontent.com:sub" = "repo:${var.github_repo}:*"
#           }
#         }
#       }
#     ]
#   })

#   tags = {
#     Name = "${var.name_prefix}-github-deploy-role"
#   }
# }

# resource "aws_iam_role_policy" "github_ssm_deploy" {
#   count = var.github_repo != "" ? 1 : 0

#   name = "${var.name_prefix}-github-ssm-deploy"
#   role = aws_iam_role.github_deploy[0].id

#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Allow"
#         Action = [
#           "ssm:SendCommand",
#           "ssm:GetCommandInvocation",
#           "ec2:DescribeInstances"
#         ]
#         Resource = "*"
#       }
#     ]
#   })
# }
