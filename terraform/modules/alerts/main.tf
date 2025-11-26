resource "azurerm_monitor_action_group" "group" {
  name                = "App-Insights-Alerts-${upper(var.env)}"
  short_name          = "MonitorAlert"
  enabled             = true
  resource_group_name = var.resource_group_name
  email_receiver {
    name          = "Monitoring team"
    email_address = "ysc-q-monitoring@devbridge.com"
  }

  email_receiver {
    name          = "Engineering team"
    email_address = "YSCQEngineering@Spaceclub.com"
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert" "availability" {
  count               = var.availability_alerts ? 1 : 0
  name                = "YSCQ availability has dropped lower than 99.8 percent"
  location            = var.resource_group_location
  resource_group_name = var.resource_group_name
  enabled             = true
  severity            = 1
  frequency           = 15
  time_window         = 360
  data_source_id      = var.app_insights_id
  query               = <<-QUERY
  let dataset=requests
  | where client_Type != "Browser"
  | where client_CountryOrRegion <> "Republic of Lithuania"
  | extend Op=case(name startswith "OPTIONS", "OPTIONS", name startswith "GET", "GET", name startswith "POST", "POST", name startswith "PUT", "PUT", name startswith "PATCH", "PATCH", name startswith "DELETE", "DELETE", "OTHER")
  ;
  dataset
  | summarize  AggregatedValue=(1.0 - (sumif(itemCount, toint(resultCode) >= 500)) * 1.0 / (sum(itemCount))) * 1000 by bin(timestamp, 1d)
  | order by timestamp asc
  QUERY
  trigger {
    operator  = "LessThan"
    threshold = 998
    metric_trigger {
      metric_trigger_type = "Total"
      operator            = "GreaterThan"
      threshold           = 1
    }
  }
  action {
    action_group  = [azurerm_monitor_action_group.group.id]
    email_subject = "[${upper(var.env)}] YSCQ availability has dropped lower than 99.8 percent"
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert" "exceptions" {
  count               = var.exceptions_alerts ? 1 : 0
  name                = "YSCQ has thrown abnormal number of exceptions"
  location            = var.resource_group_location
  resource_group_name = var.resource_group_name
  enabled             = true
  severity            = 1
  frequency           = 15
  time_window         = 15
  data_source_id      = var.app_insights_id
  query               = <<-QUERY
  exceptions
  | where client_Type != "Browser"
  | where outerMessage !has "Operation cancelled by user." and innermostMessage !has "Operation cancelled by user." and outerMessage !has "A task was canceled."
  | where outerMessage !has "Execution Timeout Expired." and type != "System.Net.Sockets.SocketException"
  | where not(outerType == "Microsoft.EntityFrameworkCore.DbUpdateException" and innermostMessage startswith "Cannot insert duplicate key row in object")
  | where not(outerType == "DotNetCore.CAP.Internal.SubscriberExecutionFailedException" and type == "Microsoft.EntityFrameworkCore.DbUpdateConcurrencyException")
  | project message = strcat(outerType, ': ', outerMessage, ' > ', innermostMessage)
  QUERY
  trigger {
    operator  = "GreaterThanOrEqual"
    threshold = 5
  }
  action {
    action_group  = [azurerm_monitor_action_group.group.id]
    email_subject = "[${upper(var.env)}] YSCQ abnormal exception count was thrown"
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}
