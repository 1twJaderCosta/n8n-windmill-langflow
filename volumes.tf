# Configuração de volumes persistentes para PostgreSQL e Langflow
# Este arquivo configura o armazenamento persistente para os dados

# Azure Storage Account para volumes persistentes
resource "azurerm_storage_account" "persistent_storage" {
  name                     = "${var.project_name}-storage"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  
  tags = var.tags
}



# File Share para dados do Langflow
resource "azurerm_storage_share" "langflow_data" {
  name                 = "langflow-data"
  storage_account_name = azurerm_storage_account.persistent_storage.name
  quota                = 5   # 5GB para dados do Langflow
}

# File Share para dados do n8n
resource "azurerm_storage_share" "n8n_data" {
  name                 = "n8n-data"
  storage_account_name = azurerm_storage_account.persistent_storage.name
  quota                = 5   # 5GB para dados do n8n
}

# File Share para dados do Windmill
resource "azurerm_storage_share" "windmill_data" {
  name                 = "windmill-data"
  storage_account_name = azurerm_storage_account.persistent_storage.name
  quota                = 5   # 5GB para dados do Windmill
}



resource "azurerm_container_app_environment_storage" "langflow_storage" {
  name                         = "langflow-data"
  container_app_environment_id = azurerm_container_app_environment.environment.id
  account_name                 = azurerm_storage_account.persistent_storage.name
  access_key                   = azurerm_storage_account.persistent_storage.primary_access_key
  share_name                   = azurerm_storage_share.langflow_data.name
  access_mode                  = "ReadWrite"
}

resource "azurerm_container_app_environment_storage" "n8n_storage" {
  name                         = "n8n-data"
  container_app_environment_id = azurerm_container_app_environment.environment.id
  account_name                 = azurerm_storage_account.persistent_storage.name
  access_key                   = azurerm_storage_account.persistent_storage.primary_access_key
  share_name                   = azurerm_storage_share.n8n_data.name
  access_mode                  = "ReadWrite"
}

resource "azurerm_container_app_environment_storage" "windmill_storage" {
  name                         = "windmill-data"
  container_app_environment_id = azurerm_container_app_environment.environment.id
  account_name                 = azurerm_storage_account.persistent_storage.name
  access_key                   = azurerm_storage_account.persistent_storage.primary_access_key
  share_name                   = azurerm_storage_share.windmill_data.name
  access_mode                  = "ReadWrite"
}

# Outputs para informações de storage
output "storage_account_name" {
  value = azurerm_storage_account.persistent_storage.name
}

output "storage_account_key" {
  value     = azurerm_storage_account.persistent_storage.primary_access_key
  sensitive = true
}
