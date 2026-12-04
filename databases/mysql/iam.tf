resource "aws_iam_role" "mysql" {
    name = "${var.project}-${var.environment}-${local.component}-iam-role"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })

  tags = local.common_tags
}


resource "aws_iam_policy" "mysql_aws_ssm" {

    name = "${var.project}-${var.environment}-${local.component}-policy"

    policy = jsonencode({
	"Version": "2012-10-17",
	"Statement": [
		{
			"Sid": "VisualEditor0",
			"Effect": "Allow",
			"Action": "ssm:GetParameter",
			"Resource": "arn:aws:ssm:us-east-1:766577085970:parameter/roboshop/dev/mysql/mysql_secure_installation"
		},
		{
			"Sid": "VisualEditor1",
			"Effect": "Allow",
			"Action": "ssm:DescribeParameters",
			"Resource": "*"
		}
	]
})
  
}

resource "aws_iam_policy_role_attachment" "mysql" {

    name = "${var.project}-${var.environment}-${local.component}-policy-attatchement"
    roles = aws_iam_role.mysql.name
    policy_arn = aws_iam_policy.mysql_aws_ssm.arn
  
}

resource "aws_iam_instance_profile" "mysql_ec2_profile" {
  name = "${var.project}-${var.environment}-${local.component}_ec2_profile"
  role = aws_iam_role.mysql.name
}