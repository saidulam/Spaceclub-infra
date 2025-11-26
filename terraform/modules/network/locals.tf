locals {
  suffix             = length(var.suffix) > 0 ? "-${var.suffix}" : ""
  subnets            = cidrsubnets(var.vnet_address_space, 1, 3, 3, 3, 3)
  aks_subnet         = local.subnets[0]
  end_subnet         = local.subnets[1]
  mgt_subnet         = local.subnets[2]
  vpn_subnet         = local.subnets[3]
  rs_subnet          = local.subnets[4] # Reserved
  sendgrid_ip_ranges = ["0.0.0.0/1", "128.0.0.0/1"] # Temporary workaround for ISD (till we'll be whitelisted to use Accenture SMTP Gateways)
}
