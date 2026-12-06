## Design: private ingestion for Energy

The shared Terraform module defines the feature. Each domain decides whether
to request it. The feature is off by default.

- Energy explicitly enables the feature in its dev configuration.
- Market does not request it, so its configuration stays unchanged.
- If Market accidentally enables it later, the shared module's precondition
  makes the Terraform plan fail. The default is for convenience; the
  precondition is the guard against accidental use.

Proposed data path:
Approved external database → private connection → Energy ingestion job
in Databricks dev → Energy's destination table.

Terraform does not move the data. In this exercise it only shows whether
the capability would be enabled. The connection and job are not deployed.

Assumed ownership:
- Source team: owns the database and explains what its records and timestamps mean.
- Platform team: owns the shared module, private connectivity, and access controls.
- Energy data team: owns the ingestion job, data quality checks, and destination table.

## Local Terraform validation

I ran `terraform plan` for both domains. Energy planned two resources:
the existing domain configuration and the new mock private ingestion resource.
Market planned only its existing domain configuration. This confirms that
Energy opts in and Market retains its original behavior.

These were local previews. No resources were deployed, and the plans do not
test real database connectivity or data ingestion.
