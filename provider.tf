terraform {
  # backend"azurerm"{
  #     resource_group_name = "rozy"
  #     storage_account_name = "storerozy"
  #     container_name="rozy-container"
  # key = "nameofstatefile.terraform.tfstate"
  # }
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=5.16.0"
    }

  }

}

provider "azurerm" {
  features {}
#   subscription_id = "24c0d33c-4f5c-44c2-a180-c23860f5f64b"
}