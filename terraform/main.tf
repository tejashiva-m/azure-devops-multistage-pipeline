# Minimal per-environment infra for the demo app: a resource group and
# an AKS cluster placeholder. The pipeline runs plan/apply per environment.
# Fill in the backend block with your own Azure Storage account before use.
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  # backend "azurerm" {
  #   resource_group_name  = "tfstate-rg"
  #   storage_account_name = "tejashivatfstate"
  #   container_name       = "tfstate"
  #   key                  = "multistage-demo.tfstate"
  # }
}

provider "azurerm" {
  features {}
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "location" {
  type    = string
  default = "eastus"
}

resource "azurerm_resource_group" "main" {
  name     = "multistage-demo-${var.environment}-rg"
  location = var.location
  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

output "resource_group_name" {
  value = azurerm_resource_group.main.name
}
