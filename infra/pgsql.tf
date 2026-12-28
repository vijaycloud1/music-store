resource "azurerm_virtual_network" "vnet" {
  name                = "example-vn"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "example" {
  name                 = "example-sn"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.2.0/24"]
  service_endpoint {
    service = "Microsoft.Storage"
  }
  delegation {
    name = "fs"
    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}
resource "azurerm_private_dns_zone" "dns" {
  name                = "dns.postgres.database.azure.com"
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dnslink" {
  name                = "exampleVnetZone.com"
  private_dns_zone_id = azurerm_private_dns_zone.dns.id
  virtual_network_id  = azurerm_virtual_network.vnet.id
  depends_on          = [azurerm_subnet.example]
}

resource "azurerm_postgresql_flexible_server" "sql" {
  name                          = "apppsql"
  resource_group_name           = azurerm_resource_group.rg.name
  location                      = azurerm_resource_group.rg.location
  version                       = "12"
  delegated_subnet_id           = azurerm_subnet.example.id
  private_dns_zone_id           = azurerm_private_dns_zone.dns.id
  public_network_access_enabled = false
  administrator_login           = "psqladmin"
  administrator_password        = "Admin@12345"
  zone                          = "1"

  storage_mb   = 32768
  storage_tier = "P4"

  sku_name   = "GP_Standard_D2s_v3"
  depends_on = [azurerm_private_dns_zone_virtual_network_link.dnslink]

}
