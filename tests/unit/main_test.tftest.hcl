# Unit Tests for tf-atom-sqs-queue-redrive-allow-policy-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
#
# Assertions target plan-KNOWN values only (tf-label id, input pass-throughs,
# resource count, and the `enabled` output). Computed attributes such as the
# real policy arn/id are unknown under a mock provider and are NOT asserted on.

mock_provider "aws" {}

variables {
  # tf-label context
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module-specific required / sample inputs
  queue_url          = "https://sqs.us-east-1.amazonaws.com/123456789012/eg-test-thing-dlq"
  redrive_permission = "byQueue"
  source_queue_arns  = ["arn:aws:sqs:us-east-1:123456789012:eg-test-thing-source"]
}

# ---------------------------------------------------------------------------
# Enabled (default): module creates exactly one redrive-allow-policy resource
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "enabled output must be true when the module is enabled"
  }

  assert {
    condition     = length(aws_sqs_queue_redrive_allow_policy.this) == 1
    error_message = "exactly one aws_sqs_queue_redrive_allow_policy must be planned when enabled"
  }

  assert {
    condition     = aws_sqs_queue_redrive_allow_policy.this[0].queue_url == var.queue_url
    error_message = "queue_url must be passed through to the resource unchanged"
  }
}

# ---------------------------------------------------------------------------
# Disabled: module creates nothing
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "enabled output must be false when enabled = false"
  }

  assert {
    condition     = length(aws_sqs_queue_redrive_allow_policy.this) == 0
    error_message = "no aws_sqs_queue_redrive_allow_policy must be planned when disabled"
  }
}
