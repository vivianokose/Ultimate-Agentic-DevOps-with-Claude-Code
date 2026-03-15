---
name: tf-destroy
description: Run terraform destroy to tear down all AWS infrastructure managed by Terraform. Requires explicit user confirmation before proceeding.
allowed-tools: Bash, Read
disable-model-invocation: true
---

Before running destroy, read `terraform/terraform.tfstate` to summarise what resources will be deleted and present the list to the user.

Ask the user to confirm with yes/no before proceeding.

Once confirmed, run `cd terraform && terraform destroy -auto-approve -no-color`.

After destroy completes:
- [ ] Confirm all resources were successfully destroyed
- [ ] Report any errors and suggest fixes

If destroy fails, do NOT retry automatically. Show the error and wait for instructions.
