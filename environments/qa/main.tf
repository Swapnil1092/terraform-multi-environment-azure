terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

module "infrastructure" {
  source = "../../modules/infrastructure"

  resource_group_name = var.resource_group_name
  location            = var.location
}