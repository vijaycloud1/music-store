resource "azurerm_managed_redis" "redis" {
  name                = "redism"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku_name            = "Balanced_B0" # Replaces Basic/Standard/Premium SKUs

  default_database {
    client_protocol   = "Encrypted"
    clustering_policy = "OSSCluster"
    eviction_policy   = "VolatileLRU"
    access_keys_authentication_enabled = true
  }
}
