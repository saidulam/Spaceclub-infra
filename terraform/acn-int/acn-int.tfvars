# Global variables
env    = "int"
suffix = "yscqi"

# Accenture resources
acn_vnet_rg   = "rg273749npduksvnet"
acn_vnet_name = "CNS-AZU-273749-UKS-NPD"
acn_vms = {
  zla000530 = "51.145.16.68"
  zwa000529 = "4.234.97.47"
}

# Database variables
dbadmin                   = "int-db-admin"
dbadmin_azuread_object_id = "29eb613a-de4b-4a32-9ad8-5d46e7b8240f"
dbadmin_azuread_username  = "CNS-AZU-273749-npd-YSCQ-admin"

# Kubernetes variables
k8s_admin = "int-admin"
k8s_key   = "ssh-rsa AAAAB3NzaC1yc2EAAAABJQAAAQEAp/9fswxrjM+hfyy3OL130lI8X+X6VStRCDo7PgrPZE8CJOGHVA51dmpSCecYZVN/keQCOBavDnxrDY3MH/KW3/fgffnyhNCrlSaLCJF+jHHT/2fU+Eo3AnwR0xByRGnzdJEJF5OaF/9boOj2wpsvIlDwU1WnWIro3MeW0c6gxdAlEwpqmsVaGxc1pJuOBOh0E/nB6vlICaQ7+BoPNFD+pvsQNpsB3POSFMYxAFGgBOwB8G8fegjOwnm889p1tlp+8lPRdI0xhRbPtcRb7gi1qxq/3LErPBMPW0etLgkDalVjUkK8E5LdWqFkg0LCvXyfGK1iw/vOjEJH/b6DLJ6nkw== rsa-key-20200803"

# UK main site (UK South) variables
uk_vnet_address_space = "172.24.16.0/21"
uk_vpn_address_space  = "172.30.24.0/24"
uk_k8s_version        = "1.31.5"

# UK backup site (UK West) variables
uk_dr_vnet_address_space = "172.24.48.0/21"

# EU main site (West Europe) variables
eu_vnet_address_space = "172.24.0.0/21"

# EU backup site (North Europe) variables
eu_dr_vnet_address_space = "172.24.32.0/21"

# FrontDoor variables
fd_int_url           = "int-yscq.dev.accenture.com"
fd_int_tls_cert_name = "yscq-tls"
fd_int_pls1          = "pls-az-uks-aks-yscqi"
fd_int_whitelist_cors = [
  "https://yscqtest.b2clogin.com",
  "https://yscqi.b2clogin.com",
  "https://login.microsoftonline.com",
  "https://int-yscq.dev.accenture.com"
]
fd_qa_url            = "qa-yscq.dev.accenture.com"
fd_qa_tls_cert_name  = "yscq-tls"
fd_qa_key_vault_rg   = "az-uks-rg-yscqq"
fd_qa_key_vault_name = "acn-ysc-az-uks-vlt-q"
fd_qa_pls1           = "pls-az-uks-aks-yscqq"
fd_qa_content_rg     = "az-uks-rg-yscqq"
fd_qa_content_blob   = "acnyscazukscontentq"
fd_qa_whitelist_cors = [
  "https://yscqq.b2clogin.com",
  "https://login.microsoftonline.com",
  "https://qa-yscq.dev.accenture.com"
]

tags = {
  environment = "ACN-Integration"
  source      = "Terraform"
  airid       = "273749"
}
