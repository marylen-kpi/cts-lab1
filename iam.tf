data "aws_iam_policy_document" "readonly_permissions" {
  statement {
    sid    = "AllowReadOnlyInspection"
    effect = "Allow"
    actions = [
      "ec2:Describe*",
      "ec2:Get*",
      "iam:Get*",
      "iam:List*",
      "s3:ListAllMyBuckets",
      "s3:ListBucket",
      "s3:GetBucketLocation",
      "cloudwatch:Describe*",
      "cloudwatch:Get*",
      "cloudwatch:List*",
      "logs:Describe*",
      "logs:Get*",
      "logs:List*",
      "rds:Describe*",
      "rds:ListTagsForResource",
      "cloudformation:Describe*",
      "cloudformation:Get*",
      "cloudformation:List*",
      "sts:GetCallerIdentity",
      "tag:GetResources",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "readonly_policy" {
  name        = "lab-readonly-policy"
  description = "Custom read-only policy without write permissions"
  policy      = data.aws_iam_policy_document.readonly_permissions.json
}

resource "aws_iam_user" "viewer" {
  name = "lab-viewer"
}

resource "aws_iam_user_policy_attachment" "viewer_readonly" {
  user       = aws_iam_user.viewer.name
  policy_arn = aws_iam_policy.readonly_policy.arn
}

data "aws_iam_policy_document" "readonly_role_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = [aws_iam_user.viewer.arn]
    }
  }
}

resource "aws_iam_role" "readonly_role" {
  name               = "lab-readonly-role"
  assume_role_policy = data.aws_iam_policy_document.readonly_role_trust.json
}

resource "aws_iam_role_policy_attachment" "role_readonly" {
  role       = aws_iam_role.readonly_role.name
  policy_arn = aws_iam_policy.readonly_policy.arn
}

data "aws_iam_policy_document" "viewer_allow_assume_role" {
  statement {
    effect    = "Allow"
    actions   = ["sts:AssumeRole"]
    resources = [aws_iam_role.readonly_role.arn]
  }
}

resource "aws_iam_user_policy" "viewer_assume_role" {
  name   = "allow-assume-lab-readonly-role"
  user   = aws_iam_user.viewer.name
  policy = data.aws_iam_policy_document.viewer_allow_assume_role.json
}

output "viewer_user_arn" {
  value = aws_iam_user.viewer.arn
}

output "readonly_role_arn" {
  value = aws_iam_role.readonly_role.arn
}