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
  subscription_id = "f8682188-29e7-47cd-a651-d41306bc1042"
}
