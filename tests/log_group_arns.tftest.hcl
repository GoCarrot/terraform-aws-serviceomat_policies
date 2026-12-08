# Fake credentials: the policy documents are rendered locally, so nothing here
# calls AWS.
provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

provider "aws" {
  alias                       = "meta"
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

override_data {
  target = data.aws_ssm_parameter.organization-prefix
  values = {
    value = "myorg"
  }
}

# Only these actions are authorized against a log stream ARN. Everything else
# needs the log group ARN, which has no ":*" or ":log-stream:" suffix.
variables {
  stream_actions = ["logs:CreateLogStream", "logs:DeleteLogStream", "logs:GetLogEvents", "logs:PutLogEvents"]
}

run "log_group_actions_have_log_group_arns" {
  command = plan

  assert {
    condition = alltrue(flatten([
      for doc in [data.aws_iam_policy_document.log_access.json, data.aws_iam_policy_document.serviceomat-base.json] : [
        for s in jsondecode(doc).Statement : [
          for r in flatten([s.Resource]) : contains(flatten([s.Resource]), split(":log-stream:", trimsuffix(r, ":*"))[0])
          # Log stream form, as AWS's impacted-policies script matches it.
          # "log-group:*" (every group) isn't one.
          if length(regexall(":log-group:.*(:\\*$|:log-stream:)", r)) > 0
        ]
        if length([for a in flatten([s.Action]) : a if startswith(a, "logs:") && !contains(var.stream_actions, a)]) > 0
      ]
    ]))
    error_message = "A statement grants a log group action on a log stream ARN without also listing the log group ARN."
  }

  assert {
    condition = alltrue([
      for doc in [data.aws_iam_policy_document.log_access.json, data.aws_iam_policy_document.serviceomat-base.json] :
      length(setsubtract(
        [
          "arn:aws:logs:*:*:log-group:/myorg/server/$${aws:PrincipalTag/Environment}/service/$${aws:PrincipalTag/Service}",
          "arn:aws:logs:*:*:log-group:/myorg/server/$${aws:PrincipalTag/Environment}/service/$${aws:PrincipalTag/Service}:*",
        ],
        one([for s in jsondecode(doc).Statement : s.Resource if s.Sid == "AllowDescribeCreateLogStreams"])
      )) == 0
    ])
    error_message = "The service's own log group needs both its log group ARN and its log stream ARN."
  }
}
