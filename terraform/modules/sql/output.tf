output "base_tenant_db_id" {
  description = "ID of base_tenant_db"
  value       = azurerm_mssql_database.basetenantdb.id
}

output "catalog_db_id" {
  description = "ID of catalog_db"
  value       = length(azurerm_mssql_database.dbcatalog) > 0 ? azurerm_mssql_database.dbcatalog[0].id : null
}

output "sql_server_id" {
  description = "ID of SQL Server"
  value       = azurerm_mssql_server.sqlsrv.id
}

output "sql_server_name" {
  description = "Name of SQL Server"
  value       = azurerm_mssql_server.sqlsrv.name
}
