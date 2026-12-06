## Local Terraform validation

I ran `terraform plan` for both domains. Energy planned two resources:
the existing domain configuration and the new mock private ingestion resource.
Market planned only its existing domain configuration. This confirms that
Energy opts in and Market retains its original behavior.

These were local previews. No resources were deployed, and the plans do not
test real database connectivity or data ingestion.
