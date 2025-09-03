# Windmill using the shared PostgreSQL (same as Langflow and n8n)
# This configuration uses the existing Azure PostgreSQL Flexible Server

# Windmill Server using shared PostgreSQL
resource "azurerm_container_app" "windmill_server" {
  name                         = "windmill-server"
  container_app_environment_id = azurerm_container_app_environment.environment.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"

  ingress {
    external_enabled = true
    target_port     = 8000
    transport       = "auto"

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    container {
      name   = "windmill-server"
      image  = "ghcr.io/windmill-labs/windmill:latest"
      cpu    = 1.0
      memory = "2Gi"

      env {
        name  = "DATABASE_URL"
        value = "postgres://langflow:${var.postgres_password}@${azurerm_postgresql_flexible_server.postgres.fqdn}:5432/windmill?sslmode=require"
      }
      env {
        name  = "MODE"
        value = "server"
      }
      env {
        name  = "BASE_URL"
        value = "https://windmill-server-${azurerm_container_app_environment.environment.name}.${azurerm_container_app_environment.environment.default_domain}"
      }
      env {
        name  = "WM_SECRET"
        value = var.windmill_secret
      }
      env {
        name  = "WM_TOKEN_SECRET"
        value = var.windmill_token_secret
      }
      env {
        name  = "WM_WORKSPACE"
        value = "default"
      }

      volume_mounts {
        name = "windmill-data"
        path = "/app/data"
      }
    }

    volume {
      name         = "windmill-data"
      storage_type = "AzureFile"
      storage_name = azurerm_container_app_environment_storage.windmill_storage.name
    }
  }

  tags = {
    AppName     = "windmill-server"
    AppType     = "Public"
    Environment = "Production"
    ManagedBy   = "Terraform"
    Owner       = "DevOps Team"
    Project     = "Container Apps Demo"
  }
}

# Windmill Worker using shared PostgreSQL
resource "azurerm_container_app" "windmill_worker" {
  name                         = "windmill-worker"
  container_app_environment_id = azurerm_container_app_environment.environment.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "windmill-worker"
      image  = "ghcr.io/windmill-labs/windmill:latest"
      cpu    = 1.0
      memory = "2Gi"

      env {
        name  = "DATABASE_URL"
        value = "postgres://langflow:${var.postgres_password}@${azurerm_postgresql_flexible_server.postgres.fqdn}:5432/windmill?sslmode=require"
      }
      env {
        name  = "MODE"
        value = "worker"
      }
      env {
        name  = "WM_SECRET"
        value = var.windmill_secret
      }
      env {
        name  = "WM_WORKSPACE"
        value = "default"
      }
      env {
        name  = "WM_CONCURRENCY"
        value = "2"
      }
    }
  }

  tags = {
    AppName     = "windmill-worker"
    AppType     = "Internal"
    Environment = "Production"
    ManagedBy   = "Terraform"
    Owner       = "DevOps Team"
    Project     = "Container Apps Demo"
  }
}
