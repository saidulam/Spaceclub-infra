output "key_vault_id" {
  value = azurerm_key_vault.keyvlt.id
}

output "key_vault_name" {
  value = azurerm_key_vault.keyvlt.name
}

output "key_vault_uri" {
  value = azurerm_key_vault.keyvlt.vault_uri
}

output "key_vault_rg_name" {
  value = azurerm_key_vault.keyvlt.resource_group_name
}
