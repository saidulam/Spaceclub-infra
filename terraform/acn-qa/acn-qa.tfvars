# Global variables
env    = "qa"
suffix = "yscqq"

# Database variables
dbadmin                   = "qa-db-admin"
dbadmin_azuread_object_id = "29eb613a-de4b-4a32-9ad8-5d46e7b8240f"
dbadmin_azuread_username  = "CNS-AZU-273749-npd-YSCQ-admin"

# Accenture resources
acn_vms = {
  zla000530 = "51.145.16.68"
  zwa000529 = "4.234.97.47"
}

# Information from INT environment
int_uk_rg_name   = "az-uks-rg-yscqi"
int_uk_vnet_name = "az-uks-vnet-yscqi"

source_maps_uri = "https://acnyscazukssourcemapsi.blob.core.windows.net/source-maps"

tags = {
  environment = "ACN-QA"
  source      = "Terraform"
  airid       = "273749"
}
