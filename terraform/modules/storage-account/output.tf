output "storage_account_primary_location" {
  description = "Storage Account Primary Location"
  value       = azurerm_storage_account.sa.primary_location
}

output "storage_account_id" {
  description = "Storage Account ID"
  value       = azurerm_storage_account.sa.id
}

output "storage_account_name" {
  description = "Storage Account Name"
  value       = azurerm_storage_account.sa.name
}

output "storage_account_website_host" {
  description = "Storage Account Static Website Host Name"
  value       = azurerm_storage_account.sa.primary_web_host
}

output "storage_account_primary_blob_endpoint" {
  description = "Storage Account Primary Blob Endpoint"
  value       = azurerm_storage_account.sa.primary_blob_endpoint
}

output "storage_account_primary_blob_host" {
  description = "Storage Account Primary Blob Host"
  value       = azurerm_storage_account.sa.primary_blob_host
}

output "storage_account_primary_connection_string" {
  description = "Storage Account Primary Connection String"
  value       = azurerm_storage_account.sa.primary_connection_string
}
