# Remote state backend — S3
#
# HOW TO ENABLE:
# 1. Run `terraform init` WITHOUT the backend block first (leave it commented out).
# 2. Run `terraform apply` to create all resources including your state bucket.
# 3. Uncomment the backend block below, filling in your actual bucket name and
#    DynamoDB table (the latter is optional but recommended for state locking).
# 4. Run `terraform init -migrate-state` to copy existing local state into S3.
#
# terraform {
#   backend "s3" {
#     bucket         = "<YOUR_STATE_BUCKET_NAME>"
#     key            = "portfolio-site/terraform.tfstate"
#     region         = "af-south-1"
#     encrypt        = true
#     dynamodb_table = "<YOUR_LOCK_TABLE_NAME>"   # optional — for state locking
#   }
# }
