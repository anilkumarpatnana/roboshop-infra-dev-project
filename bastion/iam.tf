# 1. IAM Role with EC2 Trust Policy
resource "aws_iam_role" "bastion" {
  name = "${var.project}-${var.environment}-bastion-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# 2. IAM Policy for Specific S3 State Bucket
resource "aws_iam_policy" "bastion_s3" {
  name        = "${var.project}-${var.environment}-bastion-s3-policy"
  description = "Read and write access to Terraform state S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "VisualEditor0"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Resource = [
          "arn:aws:s3:::roboshop-infra-dev-state",
          "arn:aws:s3:::roboshop-infra-dev-state/*"
        ]
      }
    ]
  })
}

# 3. Attach Policy to Role
resource "aws_iam_role_policy_attachment" "bastion_s3_attach" {
  role       = aws_iam_role.bastion.name
  policy_arn = aws_iam_policy.bastion_s3.arn
}

# 4. EC2 Instance Profile (Required for EC2)
resource "aws_iam_instance_profile" "bastion" {
  name = "${var.project}-${var.environment}-bastion-profile"
  role = aws_iam_role.bastion.name
}


resource "aws_iam_policy" "bastion_ssm_parameters" {
  name        = "${var.project}-${var.environment}-bastion-ssm-parameters-policy"
  description = "Read aws ssm parameters"

  policy = jsonencode({
	"Version": "2012-10-17",
	"Statement": [
		{
			"Sid": "VisualEditor0",
			"Effect": "Allow",
			"Action": [
				"ssm:DescribeParameters",
        "ssm:GetParameter",
				"ssm:GetParameters"
			],
			"Resource": "*"
		}
	]
})
}

resource "aws_iam_role_policy_attachment" "bastion_ssm_attach" {
  role       = aws_iam_role.bastion.name
  policy_arn = aws_iam_policy.bastion_ssm_parameters.arn
}

