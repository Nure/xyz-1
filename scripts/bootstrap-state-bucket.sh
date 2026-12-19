#!/usr/bin/env bash
# Usage: bash scripts/bootstrap-state-bucket.sh "$STATE_BUCKET"
# Run exactly once per new lab bucket using the authorized bootstrap identity.
set -euo pipefail

REGION="us-west-2"
BUCKET="${1:?Usage: bash scripts/bootstrap-state-bucket.sh BUCKET_NAME}"
export AWS_PAGER=""

ACCOUNT_ID="$(aws sts get-caller-identity --region "$REGION" --query Account --output text)"
printf 'AWS account: %s\nRegion: %s\nNew bucket: %s\n' "$ACCOUNT_ID" "$REGION" "$BUCKET"
read -r -p 'Create this new lab state bucket? Type yes: ' CONFIRM
[[ "$CONFIRM" == "yes" ]] || { echo 'Cancelled.'; exit 1; }

# us-west-2 requires a LocationConstraint. Never reuse an unrelated bucket.
aws s3api create-bucket \
  --bucket "$BUCKET" \
  --region "$REGION" \
  --create-bucket-configuration "LocationConstraint=$REGION"

aws s3api put-bucket-versioning \
  --bucket "$BUCKET" --region "$REGION" \
  --expected-bucket-owner "$ACCOUNT_ID" \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket "$BUCKET" --region "$REGION" \
  --expected-bucket-owner "$ACCOUNT_ID" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

aws s3api put-public-access-block \
  --bucket "$BUCKET" --region "$REGION" \
  --expected-bucket-owner "$ACCOUNT_ID" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

echo 'Verifying bucket configuration:'
aws s3api get-bucket-location --bucket "$BUCKET" --region "$REGION" --expected-bucket-owner "$ACCOUNT_ID"
aws s3api get-bucket-versioning --bucket "$BUCKET" --region "$REGION" --expected-bucket-owner "$ACCOUNT_ID"
aws s3api get-bucket-encryption --bucket "$BUCKET" --region "$REGION" --expected-bucket-owner "$ACCOUNT_ID"
aws s3api get-public-access-block --bucket "$BUCKET" --region "$REGION" --expected-bucket-owner "$ACCOUNT_ID"
echo 'Bucket created. Wait 15 minutes from first enabling versioning before Terraform writes objects.'
echo 'If a later configuration step failed, inspect and finish securing the existing bucket; do not create a new bucket silently.'
