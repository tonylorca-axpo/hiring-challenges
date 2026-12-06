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

## Rollout and test plan

### 1. Review before rollout
I would ask the platform team to review the shared module and the Energy
team to confirm the intended source and destination. CI should run Terraform
validation and plans for both domains. Energy should gain only the ingestion
resource; Market's plan should match its baseline. I would also test an
accidental Market opt-in in a temporary test configuration: the plan must fail.

### 2. Test in Databricks dev
I would start with one small Energy-only run. First, verify that the Energy
job can read the approved database over the private connection and that
Market's identity cannot read it. Then test the sample records:

- e-41 appears twice. Confirm the unique key and duplicate rule with the
  source owner. Run the same batch twice and check that a retry does not
  double-count the reading.
- e-42 has a missing value. Ask the Energy team whether to keep it as null
  or set the row aside for review. Do not silently turn null into zero,
  or reject zero or negative values without a business rule.
- e-43 has an earlier event time but a later update time. Confirm what each
  timestamp means and which one identifies new or changed records. Run two
  batches and check that the second still picks up this update.

Before enabling a schedule, I would reconcile the input rows with the rows
written, deduplicated, or set aside. An unexplained difference, a missed
update, or unexpected Market access would stop the rollout.

### 3. Disable or roll back
If a check fails, pause the Energy job so it stops writing. Remove Energy's
opt-in setting (it defaults to false) and review both Terraform plans again:
the ingestion resource should no longer be requested for Energy, and Market
should remain unchanged. Disabling ingestion does not undo data already
written. The Energy team would identify the affected batch and correct or
reprocess it before restarting.
