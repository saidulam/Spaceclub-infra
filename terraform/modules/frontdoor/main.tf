#region Front Door Common
data "azurerm_resource_group" "rg" {
  name = var.resource_group_name
}

resource "azurerm_cdn_frontdoor_profile" "private" {
  name                     = "az-fd-${var.suffix}"
  resource_group_name      = var.resource_group_name
  sku_name                 = "Premium_AzureFrontDoor"
  response_timeout_seconds = 180
  tags                     = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_diagnostic_setting" "fd_logs" {
  name                       = "az-fd-${var.suffix}-logs"
  target_resource_id         = azurerm_cdn_frontdoor_profile.private.id
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category = "FrontDoorAccessLog"
  }
  enabled_log {
    category = "FrontDoorWebApplicationFirewallLog"
  }
  metric {
    category = "AllMetrics"
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "default" {
  name                     = "Default"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "https-only" {
  name                      = "HttpToHttpsRedirect"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.default.id
  order                     = 1
  behavior_on_match         = "Stop"
  conditions {
    request_scheme_condition {
      match_values = [
        "HTTP"
      ]
      negate_condition = false
      operator         = "Equal"
    }
  }
  actions {
    url_redirect_action {
      redirect_type        = "Moved"
      redirect_protocol    = "Https"
      destination_hostname = ""
    }
  }
}

resource "azurerm_cdn_frontdoor_rule" "accept-encoding" {
  name                      = "RemoveAcceptEncoding"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.default.id
  order                     = 2
  behavior_on_match         = "Continue"
  conditions {
    request_header_condition {
      header_name      = "Range"
      operator         = "Any"
      negate_condition = false
    }
  }
  actions {
    request_header_action {
      header_name   = "Accept-Encoding"
      header_action = "Delete"
    }
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "qs" {
  name                     = "QueryString"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "qs" {
  name                      = "QueryString"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.qs.id
  order                     = 1
  behavior_on_match         = "Stop"
  conditions {
    query_string_condition {
      match_values = [
        "^$"
      ]
      negate_condition = true
      operator         = "RegEx"
    }
  }
  actions {
    url_redirect_action {
      redirect_type        = "Moved"
      redirect_protocol    = "Https"
      destination_hostname = ""
      query_string         = "{query_string:0:0}" # Remove query string
    }
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "cache-long" {
  name                     = "CACHELONG"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "cache-long" {
  name                      = "CACHELONG"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.cache-long.id
  order                     = 1
  behavior_on_match         = "Continue"
  actions {
    route_configuration_override_action {
      compression_enabled           = true
      cache_behavior                = "OverrideAlways"
      cache_duration                = "7.00:00:00"
      query_string_caching_behavior = "IgnoreQueryString"
    }
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "cache-short" {
  name                     = "CACHESHORT"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "cache-short" {
  name                      = "CACHESHORT"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.cache-short.id
  order                     = 1
  behavior_on_match         = "Continue"
  actions {
    route_configuration_override_action {
      compression_enabled           = true
      cache_behavior                = "OverrideAlways"
      cache_duration                = "00:10:00"
      query_string_caching_behavior = "IgnoreQueryString"
    }
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "nosas" {
  name                     = "NOSAS"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "nosas" {
  name                      = "NOSAS"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.nosas.id
  order                     = 1
  behavior_on_match         = "Continue"
  actions {
    url_rewrite_action {
      source_pattern          = "/"
      destination             = "/{url_path}"
      preserve_unmatched_path = false
    }
  }
}

resource "time_rotating" "yearly" {
  rotation_years = 2
}
#endregion

#region Web Application Firewall (WAF)
resource "azurerm_cdn_frontdoor_firewall_policy" "waf" {
  name                              = "acnyscazukswaf${substr(var.suffix, -1, -1)}"
  resource_group_name               = var.resource_group_name
  sku_name                          = azurerm_cdn_frontdoor_profile.private.sku_name
  enabled                           = true
  request_body_check_enabled        = false
  mode                              = var.waf_mode
  custom_block_response_status_code = 406
  custom_block_response_body        = base64encode("<html><head><title>Blocked by Azure WAF</title></head><body>ErrorRef:{{azure-ref}}</body></html>")
  managed_rule {
    type    = "Microsoft_BotManagerRuleSet"
    version = "1.1"
    action  = "Block"
  }
  managed_rule {
    type    = "Microsoft_DefaultRuleSet"
    version = "2.1"
    action  = "Block"
    exclusion {
      match_variable = "RequestCookieNames"
      operator       = "EqualsAny"
      selector       = "*"
    }
    exclusion {
      match_variable = "QueryStringArgNames"
      operator       = "Equals"
      selector       = "ReturnUrl"
    }
    exclusion {
      match_variable = "QueryStringArgNames"
      operator       = "Equals"
      selector       = "returnUrl"
    }
  }
  custom_rule {
    name     = "WhitelistAgents"
    action   = "Allow"
    type     = "MatchRule"
    enabled  = true
    priority = 50
    match_condition {
      match_variable     = "RemoteAddr"
      operator           = "IPMatch"
      negation_condition = false
      match_values       = var.fd_whitelist_ips
    }
  }
  custom_rule {
    name                           = "TrafficThrottling"
    action                         = "Block"
    type                           = "RateLimitRule"
    enabled                        = var.fd_limit_rate
    priority                       = 100
    rate_limit_duration_in_minutes = 5
    rate_limit_threshold           = 300
    match_condition {
      match_variable     = "RemoteAddr"
      operator           = "IPMatch"
      negation_condition = true
      match_values       = var.fd_whitelist_ips
    }
    match_condition {
      match_variable     = "RequestUri"
      operator           = "Contains"
      negation_condition = false
      match_values       = ["/sso/", "/database/", "/admin-api/", "/project-api/"]
    }
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_cdn_frontdoor_security_policy" "waf" {
  name                     = "az-fd-${var.suffix}-policy"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = azurerm_cdn_frontdoor_firewall_policy.waf.id
      association {
        dynamic "domain" {
          for_each = local.env1_custom_domain ? { count = 1 } : {}
          content {
            cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_custom_domain.custom-env1[0].id
          }
        }
        dynamic "domain" {
          for_each = local.env2_custom_domain ? { count = 1 } : {}
          content {
            cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_custom_domain.custom-env2[0].id
          }
        }
        patterns_to_match = ["/*"]
      }
    }
  }
}
#endregion

#region ENV1 environment
data "azurerm_storage_account" "content-env1" {
  name                = var.fd_env1_content_blob
  resource_group_name = var.fd_env1_content_rg
}

data "azurerm_storage_containers" "containers-env1" {
  storage_account_id = data.azurerm_storage_account.content-env1.id
}

data "azurerm_storage_account_sas" "content-sas-env1" {
  connection_string = data.azurerm_storage_account.content-env1.primary_connection_string
  https_only        = true
  start             = formatdate("YYYY-MM-DD", time_rotating.yearly.rfc3339)
  expiry            = formatdate("YYYY-MM-DD", timeadd(time_rotating.yearly.rotation_rfc3339, "4320h")) # 180 days
  services {
    blob  = true
    queue = false
    table = false
    file  = false
  }
  resource_types {
    service   = false
    container = false
    object    = true
  }
  permissions {
    read    = true
    add     = false
    create  = false
    write   = false
    delete  = false
    list    = false
    update  = false
    process = false
    tag     = false
    filter  = false
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "sas-env1" {
  name                     = "SAS${upper(var.fd_env1_name)}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "sas-env1" {
  name                      = "SAS"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.sas-env1.id
  order                     = 1
  behavior_on_match         = "Continue"
  actions {
    url_rewrite_action {
      source_pattern          = "/"
      destination             = "/{url_path}${data.azurerm_storage_account_sas.content-sas-env1.sas}"
      preserve_unmatched_path = false
    }
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "maintenance-env1" {
  name                     = "MAINTENANCE${upper(var.fd_env1_name)}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "maintenance1-env1" {
  name                      = "ROUTE"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.maintenance-env1.id
  order                     = 1
  behavior_on_match         = "Continue"
  actions {
    route_configuration_override_action {
      cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.env1-content.id
      forwarding_protocol           = "HttpsOnly"
      cache_behavior                = "Disabled"
    }
  }
}

resource "azurerm_cdn_frontdoor_rule" "maintenance2-env1" {
  name                      = "REWRITE"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.maintenance-env1.id
  order                     = 2
  behavior_on_match         = "Continue"
  actions {
    url_rewrite_action {
      source_pattern          = "/"
      destination             = "/maintenance/index.html${data.azurerm_storage_account_sas.content-sas-env1.sas}"
      preserve_unmatched_path = false
    }
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "cors-env1" {
  name                     = "CORS${upper(var.fd_env1_name)}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "cors-env1" {
  count                     = length(var.fd_env1_whitelist_cors) > 0 ? 1 : 0
  name                      = "CORS"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.cors-env1.id
  order                     = 1
  behavior_on_match         = "Continue"
  conditions {
    request_header_condition {
      header_name      = "Origin"
      operator         = "Equal"
      negate_condition = false
      match_values     = var.fd_env1_whitelist_cors
    }
  }
  actions {
    response_header_action {
      header_name   = "Access-Control-Allow-Origin"
      value         = "*"
      header_action = "Overwrite"
    }
    response_header_action {
      header_name   = "Vary"
      value         = "Origin"
      header_action = "Overwrite"
    }
  }
}

resource "azurerm_cdn_frontdoor_endpoint" "env1" {
  name                     = replace(var.fd_env1_url, ".", "-")
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  tags                     = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_cdn_frontdoor_origin_group" "env1" {
  name                     = azurerm_cdn_frontdoor_endpoint.env1.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  session_affinity_enabled = false
  dynamic "health_probe" {
    for_each = local.env1_pls2_enabled ? { count = 1 } : {}
    content {
      path                = "/admin-api/health"
      request_type        = "HEAD"
      protocol            = "Https"
      interval_in_seconds = 100
    }
  }
  load_balancing {
    sample_size                        = 5
    successful_samples_required        = 3
    additional_latency_in_milliseconds = 0
  }
}

data "azurerm_private_link_service" "pls-aks-env1" {
  name                = var.fd_env1_pls1
  resource_group_name = var.fd_env1_pls1_rg
}

resource "azurerm_cdn_frontdoor_origin" "env1" {
  name                           = var.fd_env1_pls1
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.env1.id
  enabled                        = true
  certificate_name_check_enabled = true
  host_name                      = var.fd_env1_url
  origin_host_header             = var.fd_env1_url
  priority                       = 1
  weight                         = 500
  http_port                      = 80
  https_port                     = 443
  private_link {
    location               = var.fd_env1_pls1_location
    private_link_target_id = data.azurerm_private_link_service.pls-aks-env1.id
  }
}

data "azurerm_private_link_service" "pls-aks-env1-2" {
  count               = local.env1_pls2_enabled ? 1 : 0
  name                = var.fd_env1_pls2
  resource_group_name = var.fd_env1_pls2_rg
}

resource "azurerm_cdn_frontdoor_origin" "env1-2" {
  count                          = local.env1_pls2_enabled ? 1 : 0
  name                           = var.fd_env1_pls2
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.env1.id
  enabled                        = var.fd_env1_pls2_enabled
  certificate_name_check_enabled = true
  host_name                      = var.fd_env1_url
  origin_host_header             = var.fd_env1_url
  priority                       = 1
  weight                         = 500
  http_port                      = 80
  https_port                     = 443
  private_link {
    location               = var.fd_env1_pls2_location
    private_link_target_id = data.azurerm_private_link_service.pls-aks-env1-2[0].id
  }
}

data "azurerm_key_vault" "custom-env1" {
  count               = local.env1_custom_domain ? 1 : 0
  name                = var.fd_env1_key_vault_name
  resource_group_name = var.fd_env1_key_vault_rg
}

data "azurerm_key_vault_certificate" "custom-env1" {
  count        = local.env1_custom_domain ? 1 : 0
  name         = var.fd_env1_tls_cert_name
  key_vault_id = data.azurerm_key_vault.custom-env1[0].id
}

resource "azurerm_cdn_frontdoor_secret" "custom-env1" {
  count                    = local.env1_custom_domain ? 1 : 0
  name                     = "${var.fd_env1_tls_cert_name}-${var.fd_env1_name}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  secret {
    customer_certificate {
      key_vault_certificate_id = data.azurerm_key_vault_certificate.custom-env1[0].versionless_id
    }
  }
}

resource "azurerm_cdn_frontdoor_custom_domain" "custom-env1" {
  count                    = local.env1_custom_domain ? 1 : 0
  name                     = replace(var.fd_env1_url, ".", "-")
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  host_name                = var.fd_env1_url
  tls {
    cdn_frontdoor_secret_id = azurerm_cdn_frontdoor_secret.custom-env1[0].id
    certificate_type        = "CustomerCertificate"
  }
}

resource "azurerm_cdn_frontdoor_origin_group" "env1-content" {
  name                     = "${lower(var.fd_env1_name)}-content"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  session_affinity_enabled = false
  health_probe {
    path                = "/maintenance/index.html${data.azurerm_storage_account_sas.content-sas-env1.sas}"
    request_type        = "HEAD"
    protocol            = "Https"
    interval_in_seconds = 100
  }
  load_balancing {
    sample_size                        = 5
    successful_samples_required        = 3
    additional_latency_in_milliseconds = 0
  }
}

resource "azurerm_cdn_frontdoor_origin" "env1-content1" {
  name                           = data.azurerm_storage_account.content-env1.name
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.env1-content.id
  enabled                        = true
  certificate_name_check_enabled = true
  host_name                      = data.azurerm_storage_account.content-env1.primary_blob_host
  origin_host_header             = data.azurerm_storage_account.content-env1.primary_blob_host
  priority                       = 1
  weight                         = 500
  http_port                      = 80
  https_port                     = 443
}

resource "azurerm_cdn_frontdoor_origin" "env1-content2" {
  name                           = "${data.azurerm_storage_account.content-env1.name}-secondary"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.env1-content.id
  enabled                        = true
  certificate_name_check_enabled = true
  host_name                      = data.azurerm_storage_account.content-env1.secondary_blob_host
  origin_host_header             = data.azurerm_storage_account.content-env1.secondary_blob_host
  priority                       = 1
  weight                         = 500
  http_port                      = 80
  https_port                     = 443
}

resource "azurerm_cdn_frontdoor_route" "env1" {
  name                            = replace(var.fd_env1_url, ".", "-")
  cdn_frontdoor_endpoint_id       = azurerm_cdn_frontdoor_endpoint.env1.id
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.env1.id
  cdn_frontdoor_origin_ids        = concat([azurerm_cdn_frontdoor_origin.env1.id], azurerm_cdn_frontdoor_origin.env1-2.*.id)
  cdn_frontdoor_custom_domain_ids = tolist(azurerm_cdn_frontdoor_custom_domain.custom-env1.*.id)
  cdn_frontdoor_rule_set_ids      = [azurerm_cdn_frontdoor_rule_set.default.id]
  supported_protocols             = ["Http", "Https"]
  patterns_to_match               = ["/*"]
  forwarding_protocol             = "HttpsOnly"
  link_to_default_domain          = false
  https_redirect_enabled          = false # Weird default implementation with 307 Temporary Redirect
}

resource "azurerm_cdn_frontdoor_route" "env1-content" {
  name                            = "${lower(var.fd_env1_name)}-content"
  cdn_frontdoor_endpoint_id       = azurerm_cdn_frontdoor_endpoint.env1.id
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.env1-content.id
  cdn_frontdoor_origin_ids        = [azurerm_cdn_frontdoor_origin.env1-content1.id]
  cdn_frontdoor_custom_domain_ids = tolist(azurerm_cdn_frontdoor_custom_domain.custom-env1.*.id)
  # Order needs to be verified manually in Azure Portal (https://github.com/hashicorp/terraform-provider-azurerm/issues/22364)
  cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.default.id, azurerm_cdn_frontdoor_rule_set.cors-env1.id, azurerm_cdn_frontdoor_rule_set.qs.id, azurerm_cdn_frontdoor_rule_set.cache-short.id, azurerm_cdn_frontdoor_rule_set.sas-env1.id]
  cdn_frontdoor_origin_path  = "/"
  supported_protocols        = ["Http", "Https"]
  patterns_to_match          = ["/images/*", "/login/*"]
  forwarding_protocol        = "HttpsOnly"
  link_to_default_domain     = false
  https_redirect_enabled     = false # Weird default implementation with 307 Temporary Redirect
  cache {
    compression_enabled           = true
    query_string_caching_behavior = "IgnoreQueryString"
    content_types_to_compress     = local.content_types_to_compress
  }
}

resource "azurerm_cdn_frontdoor_route" "env1-cachable-content" {
  name                            = "${lower(var.fd_env1_name)}-cachable-content"
  cdn_frontdoor_endpoint_id       = azurerm_cdn_frontdoor_endpoint.env1.id
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.env1-content.id
  cdn_frontdoor_origin_ids        = [azurerm_cdn_frontdoor_origin.env1-content1.id]
  cdn_frontdoor_custom_domain_ids = tolist(azurerm_cdn_frontdoor_custom_domain.custom-env1.*.id)
  # Order needs to be verified manually in Azure Portal (https://github.com/hashicorp/terraform-provider-azurerm/issues/22364)
  cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.default.id, azurerm_cdn_frontdoor_rule_set.cors-env1.id, azurerm_cdn_frontdoor_rule_set.qs.id, azurerm_cdn_frontdoor_rule_set.cache-long.id, azurerm_cdn_frontdoor_rule_set.sas-env1.id]
  cdn_frontdoor_origin_path  = "/"
  supported_protocols        = ["Http", "Https"]
  patterns_to_match          = ["/cdn/*", "/logo/*", "/strata/*", "/thumbnail/*"]
  forwarding_protocol        = "HttpsOnly"
  link_to_default_domain     = false
  https_redirect_enabled     = false # Weird default implementation with 307 Temporary Redirect
  cache {
    compression_enabled           = true
    query_string_caching_behavior = "IgnoreQueryString"
    content_types_to_compress     = local.content_types_to_compress
  }
}

resource "azurerm_cdn_frontdoor_route" "env1-private-content" {
  name                            = "${lower(var.fd_env1_name)}-private-content"
  cdn_frontdoor_endpoint_id       = azurerm_cdn_frontdoor_endpoint.env1.id
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.env1-content.id
  cdn_frontdoor_origin_ids        = [azurerm_cdn_frontdoor_origin.env1-content1.id]
  cdn_frontdoor_custom_domain_ids = tolist(azurerm_cdn_frontdoor_custom_domain.custom-env1.*.id)
  # Order needs to be verified manually in Azure Portal (https://github.com/hashicorp/terraform-provider-azurerm/issues/22364)
  cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.default.id, azurerm_cdn_frontdoor_rule_set.cors-env1.id, azurerm_cdn_frontdoor_rule_set.nosas.id]
  cdn_frontdoor_origin_path  = "/"
  supported_protocols        = ["Http", "Https"]
  patterns_to_match          = ["/learning-journey/*"]
  forwarding_protocol        = "HttpsOnly"
  link_to_default_domain     = false
  https_redirect_enabled     = false # Weird default implementation with 307 Temporary Redirect
}

resource "azurerm_cdn_frontdoor_custom_domain_association" "custom-env1" {
  count                          = local.env1_custom_domain ? 1 : 0
  cdn_frontdoor_custom_domain_id = azurerm_cdn_frontdoor_custom_domain.custom-env1[0].id
  cdn_frontdoor_route_ids        = [azurerm_cdn_frontdoor_route.env1.id, azurerm_cdn_frontdoor_route.env1-content.id, azurerm_cdn_frontdoor_route.env1-private-content.id, azurerm_cdn_frontdoor_route.env1-cachable-content.id]
}
#endregion

#region ENV2 environment
data "azurerm_storage_account" "content-env2" {
  count               = local.env2_enabled ? 1 : 0
  name                = var.fd_env2_content_blob
  resource_group_name = var.fd_env2_content_rg
}

data "azurerm_storage_containers" "containers-env2" {
  count              = local.env2_enabled ? 1 : 0
  storage_account_id = data.azurerm_storage_account.content-env2[0].id
}

data "azurerm_storage_account_sas" "content-sas-env2" {
  count             = local.env2_enabled ? 1 : 0
  connection_string = data.azurerm_storage_account.content-env2[0].primary_connection_string
  https_only        = true
  start             = formatdate("YYYY-MM-DD", time_rotating.yearly.rfc3339)
  expiry            = formatdate("YYYY-MM-DD", timeadd(time_rotating.yearly.rotation_rfc3339, "4320h")) # 180 days
  services {
    blob  = true
    queue = false
    table = false
    file  = false
  }
  resource_types {
    service   = false
    container = false
    object    = true
  }
  permissions {
    read    = true
    add     = false
    create  = false
    write   = false
    delete  = false
    list    = false
    update  = false
    process = false
    tag     = false
    filter  = false
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "sas-env2" {
  count                    = local.env2_enabled ? 1 : 0
  name                     = "SAS${upper(var.fd_env2_name)}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "sas-env2" {
  count                     = local.env2_enabled ? 1 : 0
  name                      = "SAS"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.sas-env2[0].id
  order                     = 1
  behavior_on_match         = "Continue"
  actions {
    url_rewrite_action {
      source_pattern          = "/"
      destination             = "/{url_path}${data.azurerm_storage_account_sas.content-sas-env2[0].sas}"
      preserve_unmatched_path = false
    }
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "maintenance-env2" {
  count                    = local.env2_enabled ? 1 : 0
  name                     = "MAINTENANCE${upper(var.fd_env2_name)}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "maintenance1-env2" {
  count                     = local.env2_enabled ? 1 : 0
  name                      = "ROUTE"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.maintenance-env2[0].id
  order                     = 1
  behavior_on_match         = "Continue"
  actions {
    route_configuration_override_action {
      cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.env2-content[0].id
      forwarding_protocol           = "HttpsOnly"
      cache_behavior                = "Disabled"
    }
  }
}

resource "azurerm_cdn_frontdoor_rule" "maintenance2-env2" {
  count                     = local.env2_enabled ? 1 : 0
  name                      = "REWRITE"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.maintenance-env2[0].id
  order                     = 2
  behavior_on_match         = "Continue"
  actions {
    url_rewrite_action {
      source_pattern          = "/"
      destination             = "/maintenance/index.html${data.azurerm_storage_account_sas.content-sas-env2[0].sas}"
      preserve_unmatched_path = false
    }
  }
}

resource "azurerm_cdn_frontdoor_rule_set" "cors-env2" {
  count                    = local.env2_enabled ? 1 : 0
  name                     = "CORS${upper(var.fd_env2_name)}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
}

resource "azurerm_cdn_frontdoor_rule" "cors-env2" {
  count                     = length(var.fd_env2_whitelist_cors) > 0 ? 1 : 0
  name                      = "CORS"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.cors-env2[0].id
  order                     = 1
  behavior_on_match         = "Continue"
  conditions {
    request_header_condition {
      header_name      = "Origin"
      operator         = "Equal"
      negate_condition = false
      match_values     = var.fd_env2_whitelist_cors
    }
  }
  actions {
    response_header_action {
      header_name   = "Access-Control-Allow-Origin"
      value         = "*"
      header_action = "Overwrite"
    }
    response_header_action {
      header_name   = "Vary"
      value         = "Origin"
      header_action = "Overwrite"
    }
  }
}

resource "azurerm_cdn_frontdoor_endpoint" "env2" {
  count                    = local.env2_enabled ? 1 : 0
  name                     = replace(var.fd_env2_url, ".", "-")
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  tags                     = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_cdn_frontdoor_origin_group" "env2" {
  count                    = local.env2_enabled ? 1 : 0
  name                     = azurerm_cdn_frontdoor_endpoint.env2[0].name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  session_affinity_enabled = false
  dynamic "health_probe" {
    for_each = local.env2_pls2_enabled ? { count = 1 } : {}
    content {
      path                = "/admin-api/health"
      request_type        = "HEAD"
      protocol            = "Https"
      interval_in_seconds = 100
    }
  }
  load_balancing {
    sample_size                        = 5
    successful_samples_required        = 3
    additional_latency_in_milliseconds = 0
  }
}

data "azurerm_private_link_service" "pls-aks-env2" {
  count               = local.env2_enabled ? 1 : 0
  name                = var.fd_env2_pls1
  resource_group_name = var.fd_env2_pls1_rg
}

resource "azurerm_cdn_frontdoor_origin" "env2" {
  count                          = local.env2_enabled ? 1 : 0
  name                           = var.fd_env2_pls1
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.env2[0].id
  enabled                        = true
  certificate_name_check_enabled = true
  host_name                      = var.fd_env2_url
  origin_host_header             = var.fd_env2_url
  priority                       = 1
  weight                         = 500
  http_port                      = 80
  https_port                     = 443
  private_link {
    location               = var.fd_env2_pls1_location
    private_link_target_id = data.azurerm_private_link_service.pls-aks-env2[0].id
  }
}

data "azurerm_key_vault" "custom-env2" {
  count               = local.env2_custom_domain ? 1 : 0
  name                = var.fd_env2_key_vault_name
  resource_group_name = var.fd_env2_key_vault_rg
}

data "azurerm_key_vault_certificate" "custom-env2" {
  count        = local.env2_custom_domain ? 1 : 0
  name         = var.fd_env2_tls_cert_name
  key_vault_id = data.azurerm_key_vault.custom-env2[0].id
}

resource "azurerm_cdn_frontdoor_secret" "custom-env2" {
  count                    = local.env2_custom_domain ? 1 : 0
  name                     = "${var.fd_env2_tls_cert_name}-${var.fd_env2_name}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  secret {
    customer_certificate {
      key_vault_certificate_id = data.azurerm_key_vault_certificate.custom-env2[0].versionless_id
    }
  }
}

resource "azurerm_cdn_frontdoor_custom_domain" "custom-env2" {
  count                    = local.env2_custom_domain && local.env2_enabled ? 1 : 0
  name                     = replace(var.fd_env2_url, ".", "-")
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  host_name                = var.fd_env2_url
  tls {
    cdn_frontdoor_secret_id = azurerm_cdn_frontdoor_secret.custom-env2[0].id
    certificate_type        = "CustomerCertificate"
  }
}

resource "azurerm_cdn_frontdoor_origin_group" "env2-content" {
  count                    = local.env2_enabled ? 1 : 0
  name                     = "${lower(var.fd_env2_name)}-content"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.private.id
  session_affinity_enabled = false
  health_probe {
    path                = "/maintenance/index.html${data.azurerm_storage_account_sas.content-sas-env2[0].sas}"
    request_type        = "HEAD"
    protocol            = "Https"
    interval_in_seconds = 100
  }
  load_balancing {
    sample_size                        = 5
    successful_samples_required        = 3
    additional_latency_in_milliseconds = 0
  }
}

resource "azurerm_cdn_frontdoor_origin" "env2-content1" {
  count                          = local.env2_enabled ? 1 : 0
  name                           = data.azurerm_storage_account.content-env2[0].name
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.env2-content[0].id
  enabled                        = true
  certificate_name_check_enabled = true
  host_name                      = data.azurerm_storage_account.content-env2[0].primary_blob_host
  origin_host_header             = data.azurerm_storage_account.content-env2[0].primary_blob_host
  priority                       = 1
  weight                         = 500
  http_port                      = 80
  https_port                     = 443
}

resource "azurerm_cdn_frontdoor_origin" "env2-content2" {
  count                          = local.env2_enabled ? 1 : 0
  name                           = "${data.azurerm_storage_account.content-env2[0].name}-secondary"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.env2-content[0].id
  enabled                        = true
  certificate_name_check_enabled = true
  host_name                      = data.azurerm_storage_account.content-env2[0].secondary_blob_host
  origin_host_header             = data.azurerm_storage_account.content-env2[0].secondary_blob_host
  priority                       = 1
  weight                         = 500
  http_port                      = 80
  https_port                     = 443
}

data "azurerm_private_link_service" "pls-aks-env2-2" {
  count               = local.env2_pls2_enabled ? 1 : 0
  name                = var.fd_env2_pls2
  resource_group_name = var.fd_env2_pls2_rg
}

resource "azurerm_cdn_frontdoor_origin" "env2-2" {
  count                          = local.env2_pls2_enabled ? 1 : 0
  name                           = var.fd_env2_pls2
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.env2[0].id
  enabled                        = var.fd_env2_pls2_enabled
  certificate_name_check_enabled = true
  host_name                      = var.fd_env2_url
  origin_host_header             = var.fd_env2_url
  priority                       = 1
  weight                         = 500
  http_port                      = 80
  https_port                     = 443
  private_link {
    location               = var.fd_env2_pls2_location
    private_link_target_id = data.azurerm_private_link_service.pls-aks-env2-2[0].id
  }
}

resource "azurerm_cdn_frontdoor_route" "env2" {
  count                           = local.env2_enabled ? 1 : 0
  name                            = replace(var.fd_env2_url, ".", "-")
  cdn_frontdoor_endpoint_id       = azurerm_cdn_frontdoor_endpoint.env2[0].id
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.env2[0].id
  cdn_frontdoor_origin_ids        = concat([azurerm_cdn_frontdoor_origin.env2[0].id], azurerm_cdn_frontdoor_origin.env2-2.*.id)
  cdn_frontdoor_custom_domain_ids = tolist(azurerm_cdn_frontdoor_custom_domain.custom-env2.*.id)
  cdn_frontdoor_rule_set_ids      = [azurerm_cdn_frontdoor_rule_set.default.id]
  supported_protocols             = ["Http", "Https"]
  patterns_to_match               = ["/*"]
  forwarding_protocol             = "HttpsOnly"
  link_to_default_domain          = false
  https_redirect_enabled          = false # Weird default implementation with 307 Temporary Redirect
}

resource "azurerm_cdn_frontdoor_route" "env2-content" {
  count                           = local.env2_enabled ? 1 : 0
  name                            = "${lower(var.fd_env2_name)}-content"
  cdn_frontdoor_endpoint_id       = azurerm_cdn_frontdoor_endpoint.env2[0].id
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.env2-content[0].id
  cdn_frontdoor_origin_ids        = [azurerm_cdn_frontdoor_origin.env2-content1[0].id]
  cdn_frontdoor_custom_domain_ids = tolist(azurerm_cdn_frontdoor_custom_domain.custom-env2.*.id)
  # Order needs to be verified manually in Azure Portal (https://github.com/hashicorp/terraform-provider-azurerm/issues/22364)
  cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.default.id, azurerm_cdn_frontdoor_rule_set.cors-env2[0].id, azurerm_cdn_frontdoor_rule_set.qs.id, azurerm_cdn_frontdoor_rule_set.cache-short.id, azurerm_cdn_frontdoor_rule_set.sas-env2[0].id]
  cdn_frontdoor_origin_path  = "/"
  supported_protocols        = ["Http", "Https"]
  patterns_to_match          = ["/images/*", "/login/*"]
  forwarding_protocol        = "HttpsOnly"
  link_to_default_domain     = false
  https_redirect_enabled     = false # Weird default implementation with 307 Temporary Redirect
  cache {
    compression_enabled           = true
    query_string_caching_behavior = "IgnoreQueryString"
    content_types_to_compress     = local.content_types_to_compress
  }
}

resource "azurerm_cdn_frontdoor_route" "env2-cachable-content" {
  count                           = local.env2_enabled ? 1 : 0
  name                            = "${lower(var.fd_env2_name)}-cachable-content"
  cdn_frontdoor_endpoint_id       = azurerm_cdn_frontdoor_endpoint.env2[0].id
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.env2-content[0].id
  cdn_frontdoor_origin_ids        = [azurerm_cdn_frontdoor_origin.env2-content1[0].id]
  cdn_frontdoor_custom_domain_ids = tolist(azurerm_cdn_frontdoor_custom_domain.custom-env2.*.id)
  # Order needs to be verified manually in Azure Portal (https://github.com/hashicorp/terraform-provider-azurerm/issues/22364)
  cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.default.id, azurerm_cdn_frontdoor_rule_set.cors-env2[0].id, azurerm_cdn_frontdoor_rule_set.qs.id, azurerm_cdn_frontdoor_rule_set.cache-long.id, azurerm_cdn_frontdoor_rule_set.sas-env2[0].id]
  cdn_frontdoor_origin_path  = "/"
  supported_protocols        = ["Http", "Https"]
  patterns_to_match          = ["/cdn/*", "/logo/*", "/strata/*", "/thumbnail/*"]
  forwarding_protocol        = "HttpsOnly"
  link_to_default_domain     = false
  https_redirect_enabled     = false # Weird default implementation with 307 Temporary Redirect
  cache {
    compression_enabled           = true
    query_string_caching_behavior = "IgnoreQueryString"
    content_types_to_compress     = local.content_types_to_compress
  }
}

resource "azurerm_cdn_frontdoor_route" "env2-private-content" {
  count                           = local.env2_enabled ? 1 : 0
  name                            = "${lower(var.fd_env2_name)}-private-content"
  cdn_frontdoor_endpoint_id       = azurerm_cdn_frontdoor_endpoint.env2[0].id
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.env2-content[0].id
  cdn_frontdoor_origin_ids        = [azurerm_cdn_frontdoor_origin.env2-content1[0].id]
  cdn_frontdoor_custom_domain_ids = tolist(azurerm_cdn_frontdoor_custom_domain.custom-env2.*.id)
  # Order needs to be verified manually in Azure Portal (https://github.com/hashicorp/terraform-provider-azurerm/issues/22364)
  cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.default.id, azurerm_cdn_frontdoor_rule_set.cors-env2[0].id, azurerm_cdn_frontdoor_rule_set.nosas.id]
  cdn_frontdoor_origin_path  = "/"
  supported_protocols        = ["Http", "Https"]
  patterns_to_match          = ["/learning-journey/*"]
  forwarding_protocol        = "HttpsOnly"
  link_to_default_domain     = false
  https_redirect_enabled     = false # Weird default implementation with 307 Temporary Redirect
}

resource "azurerm_cdn_frontdoor_custom_domain_association" "custom-env2" {
  count                          = local.env2_custom_domain && local.env2_enabled ? 1 : 0
  cdn_frontdoor_custom_domain_id = azurerm_cdn_frontdoor_custom_domain.custom-env2[0].id
  cdn_frontdoor_route_ids        = [azurerm_cdn_frontdoor_route.env2[0].id, azurerm_cdn_frontdoor_route.env2-content[0].id, azurerm_cdn_frontdoor_route.env2-private-content[0].id, azurerm_cdn_frontdoor_route.env2-cachable-content[0].id]
}
#endregion
