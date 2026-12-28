mock_provider "aws" {}

run "roles_and_policies" {
  command = plan
  assert {
    condition = (
      jsondecode(aws_iam_role.app.assume_role_policy).Statement[0].Principal.Service == "ec2.amazonaws.com" &&
      jsondecode(aws_iam_role.app.assume_role_policy).Statement[0].Action == "sts:AssumeRole"
    )
    error_message = "Expected only the EC2 service trust statement."
  }
  assert {
    condition = (
      jsondecode(aws_iam_policy.read.policy).Statement[0].Effect == "Allow" &&
      jsondecode(aws_iam_policy.read.policy).Statement[0].Action == "s3:GetObject" &&
      jsondecode(aws_iam_policy.read.policy).Statement[0].Resource == "arn:aws:s3:::dme-dev-example/*" &&
      aws_iam_role_policy_attachment.read.role == aws_iam_role.app.name
    )
    error_message = "Expected a bounded read-only policy attached to the role."
  }
  assert {
    condition = aws_iam_instance_profile.app.role == aws_iam_role.app.name
    error_message = "The instance profile must contain the application role."
  }
}
