terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.3"
    }
  }
}

provider "azurerm" {
  features {}
}
  resource "azurerm_resource_group" "example" {
  name     = "automation"
  location = "Central India"

  tags = {
    environment = "Production"
    owner       = "PlatformTeam"
    managed_by  = "Terraform"
  }
}
