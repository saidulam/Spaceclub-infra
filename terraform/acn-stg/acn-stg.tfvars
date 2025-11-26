# Global variables
env    = "stg"
suffix = "yscqs"

# Spaceclub resources
acn_vnet_rg   = "rg273749prduksvnet"
acn_vnet_name = "CNS-AZU-273749-UKS-PRD"
acn_vms = {
  zww000924 = "20.254.97.210"
}

# Database variables
dbadmin                   = "stg-db-admin"
dbadmin_azuread_object_id = "82f50064-151b-428d-beed-374a17c777a9"
dbadmin_azuread_username  = "CNS-AZU-273749-prd-YSCQ-admin"

# Kubernetes variables
k8s_admin = "stg-admin"
k8s_key   = "ssh-rsa AAAAB3NzaC1yc2EAAAABJQAAAQEAp/9fswxrjM+hfyy3OL130lI8X+X6VStRCDo7PgrPZE8CJOGHVA51dmpSCecYZVN/keQCOBavDnxrDY3MH/KW3/fgffnyhNCrlSaLCJF+jHHT/2fU+Eo3AnwR0xByRGnzdJEJF5OaF/9boOj2wpsvIlDwU1WnWIro3MeW0c6gxdAlEwpqmsVaGxc1pJuOBOh0E/nB6vlICaQ7+BoPNFD+pvsQNpsB3POSFMYxAFGgBOwB8G8fegjOwnm889p1tlp+8lPRdI0xhRbPtcRb7gi1qxq/3LErPBMPW0etLgkDalVjUkK8E5LdWqFkg0LCvXyfGK1iw/vOjEJH/b6DLJ6nkw== rsa-key-20200803"

# UK main site (UK South) variables
uk_vnet_address_space = "172.26.16.0/21"
uk_vpn_address_space  = "172.30.24.0/24"
uk_k8s_version        = "1.30.6"

# UK backup site (UK West) variables
uk_dr_vnet_address_space = "172.26.48.0/21"

# EU main site (West Europe) variables
eu_vnet_address_space = "172.26.0.0/21"

# EU backup site (North Europe) variables
eu_dr_vnet_address_space = "172.26.32.0/21"

# US main site (East US 2) variables
us_vnet_address_space = "172.26.128.0/21"

# US backup site (Central US) variables
us_dr_vnet_address_space = "172.26.160.0/21"

# AU main site (Australia East) variables
au_vnet_address_space = "172.26.64.0/21"

# AU backup site (Australia Southeast) variables
au_dr_vnet_address_space = "172.26.96.0/21"

# Information from PRD environment
prd_uk_rg_name         = "az-uks-rg-yscqp"
prd_uk_uaidentity_name = "az-uks-uai-yscqp"

source_maps_uri = "https://acnyscazukssourcemapsi.blob.core.windows.net/source-maps"

# Data Factory variables
df_tenant_id           = "89b5105d-1652-49dc-8fe3-9fe6bbed4f2e"
df_snowflake_account   = "ki79739.uk-south.azure"
df_snowflake_warehouse = "COMPUTE_WH"
df_snowflake_database  = "YSCQ_STG"
df_snowflake_user      = "YSCQ_STG"
df_snowflake_role      = "YSCQ_STG_ADMIN"

tags = {
  environment = "ACN-Staging"
  source      = "Terraform"
  airid       = "273749"
}
