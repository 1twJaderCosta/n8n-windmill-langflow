# Azure Database for PostgreSQL Flexible Server
resource "azurerm_postgresql_flexible_server" "postgres" {
  name                   = "${var.project_name}-postgres"
  resource_group_name    = azurerm_resource_group.rg.name
  location               = azurerm_resource_group.rg.location
  version                = "16"
  administrator_login    = "langflow"
  administrator_password = var.postgres_password
  storage_mb             = 32768
  sku_name               = "B_Standard_B1ms"
  zone                   = "1"
  
  tags = var.tags
}

# Firewall rule para permitir acesso do Container Apps
resource "azurerm_postgresql_flexible_server_firewall_rule" "container_apps" {
  name             = "container-apps-access"
  server_id        = azurerm_postgresql_flexible_server.postgres.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "255.255.255.255"
}

# Database para o Langflow
resource "azurerm_postgresql_flexible_server_database" "langflow_db" {
  name      = "langflow"
  server_id = azurerm_postgresql_flexible_server.postgres.id
  collation = "en_US.utf8"
  charset   = "utf8"
}



# Outputs para informações do PostgreSQL
output "postgres_server_name" {
  value = azurerm_postgresql_flexible_server.postgres.name
}

output "postgres_fqdn" {
  value = azurerm_postgresql_flexible_server.postgres.fqdn
}

output "postgres_connection_string" {
  value     = "postgresql://langflow:${var.postgres_password}@${azurerm_postgresql_flexible_server.postgres.fqdn}:5432/langflow"
  sensitive = true
}
