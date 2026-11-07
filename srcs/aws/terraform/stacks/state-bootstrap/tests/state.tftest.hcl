mock_provider "aws" {
  mock_resource "aws_s3_bucket" { defaults = { arn = "arn:aws:s3:::metaverse-state-fixture", id = "metaverse-state-fixture" } }
}
variables {
  bucket_name = "metaverse-state-fixture"
  region      = "ap-northeast-2"
  profile     = "fixture-account-1"
  account_id  = "111111111111"
}
run "state_protection" {
  command = apply
  assert {
    condition     = aws_s3_bucket_public_access_block.state.block_public_policy && aws_s3_bucket_public_access_block.state.restrict_public_buckets && !aws_s3_bucket.state.force_destroy
    error_message = "Terraform state must not be public or automatically emptied on destruction."
  }
  assert {
    condition     = output.backend.encrypt && output.backend.use_lockfile && aws_s3_bucket_versioning.state.versioning_configuration[0].status == "Enabled"
    error_message = "Backend instructions must retain encryption, locking and recoverable versions."
  }
}
