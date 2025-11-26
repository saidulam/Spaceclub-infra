terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.16.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~>0.12.0"
    }
  }
}

provider "azurerm" {
  features {}
  tenant_id       = "e0793d39-0939-496d-b129-198edd916feb"
  subscription_id = "3ba0d7b1-a88e-4459-b1fa-50d8e01fcb3f"
}
