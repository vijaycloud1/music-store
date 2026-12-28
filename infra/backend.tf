terraform {
  backend "azurerm" {
    resource_group_name  = "vs-rg"
    storage_account_name = "vsstorageaccount12"  # <- use module output
    container_name       = "tfstate"
    key                  = "terraform1.tfstate"
    use_azuread_auth     = true
  }
}

