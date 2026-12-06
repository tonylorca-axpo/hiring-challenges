resource "terraform_data" "domain_configuration" {
  input = {
    domain               = var.domain
    environment          = var.environment
    catalog_name         = var.catalog_name
    data_classification  = var.data_classification
    owner_group          = var.owner_group
  }
}

resource "terraform_data" "private_ingestion" {
  count = var.enable_external_database_ingestion ? 1 : 0

  input = {
    domain = var.domain
  }

  lifecycle {
    precondition {
      condition     = var.domain == "energy"
      error_message = "Private database ingestion is approved only for Energy."
    }
  }
}
