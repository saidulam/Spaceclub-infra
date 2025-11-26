# Global variables
env    = "prd"
suffix = "yscqp"

# Spaceclub resources
acn_vnet_rg   = "rg273749prduksvnet"
acn_vnet_name = "CNS-AZU-273749-UKS-PRD"
acn_vms = {
  zww000924 = "20.254.97.210"
}

# Database variables
dbadmin                   = "prd-db-admin"
dbadmin_azuread_object_id = "82f50064-151b-428d-beed-374a17c777a9"
dbadmin_azuread_username  = "CNS-AZU-273749-prd-YSCQ-admin"

# Kubernetes variables
k8s_admin = "prd-admin"
k8s_key   = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQChQbX2DoVO8HSSRqXJL/chfPiglEVECOKXljaO83E0OtNci66oYjgJypABiFgMQpxXFDMM1ZWla4zy9kTGH49sNZUoGFtmZ+2svICjkvngMlWSOGsNVrH00HfLdQ6SB3NEWzMXVJJMDoG4Lo5uOIlKJLqIZA9Q1G+iseE3pQaWoty4N8f6m9y76VgN1lpwbVOE5VyG43lBEut53w2PoL9kgZ8p6CcA3oylCGBshfz1hfpIPxr8OIeotOeBfabmTuYiLLp1+GUOPR/ubvcLrTCu9KTK3l1cFdgM6qqdbyljwuS0ooycT9EgA4opViOSVuY4GzBKboJB7pjQpA9uovNR YSCQ"

# UK main site (UK South) variables
uk_vnet_address_space = "172.27.16.0/21"
uk_vpn_address_space  = "172.30.24.0/24"
uk_k8s_version        = "1.30.6"

# UK backup site (UK West) variables
uk_dr_vnet_address_space = "172.27.48.0/21"
uk_dr_k8s_version        = "1.30.6"

# EU main site (West Europe) variables
eu_vnet_address_space = "172.27.0.0/21"

# EU backup site (North Europe) variables
eu_dr_vnet_address_space = "172.27.32.0/21"

# US main site (East US 2) variables
us_vnet_address_space = "172.27.128.0/21"

# US backup site (Central US) variables
us_dr_vnet_address_space = "172.27.160.0/21"

# AU main site (Australia East) variables
au_vnet_address_space = "172.27.64.0/21"

# AU backup site (Australia Southeast) variables
au_dr_vnet_address_space = "172.27.96.0/21"

source_maps_uri = "https://acnyscazukssourcemapsi.blob.core.windows.net/source-maps"

# Data Factory variables
df_snowflake_account   = "ki79739.uk-south.azure"
df_snowflake_warehouse = "COMPUTE_WH"
df_snowflake_database  = "YSCQ_PRD"
df_snowflake_user      = "YSCQ_PRD"
df_snowflake_role      = "YSCQ_PRD_ADMIN"

# FrontDoor variables
fd_stg_url            = "stg-yscq.dev.Spaceclub.com"
fd_stg_tls_cert_name  = "yscq-tls"
fd_stg_key_vault_rg   = "az-uks-rg-yscqs"
fd_stg_key_vault_name = "acn-ysc-az-uks-vlt-s"
fd_env1_pls1_rg       = "az-uks-rg-aks-yscqs"
fd_stg_pls1           = "pls-az-uks-aks-yscqs"
fd_stg_content_rg     = "az-uks-rg-yscqs"
fd_stg_content_blob   = "acnyscazukscontents"
fd_stg_whitelist_cors = [
  "https://yscqs.b2clogin.com",
  "https://stg-yscq.dev.Spaceclub.com"
]
fd_prd_url            = "q.ysc.com"
fd_prd_tls_cert_name  = "yscq-tls"
fd_prd_key_vault_rg   = "az-uks-rg-yscqp"
fd_prd_key_vault_name = "acn-ysc-az-uks-vlt-p"
fd_prd_pls1           = "pls-az-uks-aks-yscqp"
fd_prd_pls2           = "pls-az-ukw-aks-yscqp"
fd_prd_content_rg     = "az-uks-rg-yscqp"
fd_prd_content_blob   = "acnyscazukscontentp"
fd_prd_whitelist_cors = [
  "https://yscqp.b2clogin.com",
  "https://q.ysc.com"
]

tags = {
  environment = "ACN-Production"
  source      = "Terraform"
  airid       = "273749"
}
