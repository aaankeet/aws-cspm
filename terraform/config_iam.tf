# AWS Config Role
data "aws_iam_policy_document" "config_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}
# AWSServiceRoleForConfig is required by SecurityHubCSPM
# It is managed by AWS so no need to attach customer-managed role policy.
data "aws_iam_role" "config_service_linked" {
  name = "AWSServiceRoleForConfig"
}

resource "aws_iam_role" "config_role" {
  name               = "${var.project_name}-config-role"
  assume_role_policy = data.aws_iam_policy_document.config_assume_role.json
}

resource "aws_iam_role_policy_attachment" "config_managed_policy" {
  role       = aws_iam_role.config_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}
