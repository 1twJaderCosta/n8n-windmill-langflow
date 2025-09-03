# Configuração de múltiplas aplicações
# Este arquivo define todas as aplicações que serão deployadas

locals {
  # Lista de aplicações a serem deployadas
  apps = {
    mcp-duckduckgo = {
      name        = "mcp-duckduckgo"
      image_name  = "mcp-duckduckgo"
      image_tag   = "latest"
      cpu         = 0.5
      memory      = "1Gi"
      port        = 3000
      env_vars = {
        NODE_ENV = "production"
        PORT     = "3000"
      }
      ingress = {
        external_enabled = true
        target_port     = 3000
        allow_insecure  = false
      }
    }
    

    

    
    langflow = {
      name        = "langflow"
      image_name  = "langflowai/langflow"
      image_tag   = "latest"
      cpu         = 1.0
      memory      = "2Gi"
      port        = 7860
      env_vars = {
        LANGFLOW_DATABASE_URL = "postgresql://langflow:${var.postgres_password}@${azurerm_postgresql_flexible_server.postgres.fqdn}:5432/langflow"
        LANGFLOW_CONFIG_DIR   = "/app/langflow"
        LANGFLOW_HOST         = "0.0.0.0"
        PORT                  = "7860"
        LANGFLOW_SAVE_DB_IN_CONFIG_DIR = "true"
        LANGFLOW_AUTO_LOGIN   = "False"
        LANGFLOW_SUPERUSER    = var.langflow_superuser
        LANGFLOW_SUPERUSER_PASSWORD = var.langflow_superuser_password
        LANGFLOW_SECRET_KEY   = var.langflow_secret_key
        LANGFLOW_NEW_USER_IS_ACTIVE = "True"
        LANGFLOW_DISABLE_TELEMETRY = "true"
      }
      ingress = {
        external_enabled = true
        target_port     = 7860
        allow_insecure  = false
      }
    }
    
    n8n = {
      name        = "n8n"
      image_name  = "n8nio/n8n"
      image_tag   = "latest"
      cpu         = 1.0
      memory      = "2Gi"
      port        = 5678
      env_vars = {
        N8N_BASIC_AUTH_ACTIVE = "true"
        N8N_BASIC_AUTH_USER = var.n8n_admin_user
        N8N_BASIC_AUTH_PASSWORD = var.n8n_admin_password
        DB_TYPE = "postgresdb"
        DB_POSTGRESDB_HOST = azurerm_postgresql_flexible_server.postgres.fqdn
        DB_POSTGRESDB_PORT = "5432"
        DB_POSTGRESDB_USER = "langflow"
        DB_POSTGRESDB_PASSWORD = var.postgres_password
        DB_POSTGRESDB_DATABASE = "n8n"
        DB_POSTGRESDB_SCHEMA = "n8n"
        DB_POSTGRESDB_SSL_REJECT_UNAUTHORIZED = "false"
        N8N_HOST = "0.0.0.0"
        N8N_PORT = "5678"
        N8N_PROTOCOL = "https"
        WEBHOOK_URL = "https://n8n-${azurerm_container_app_environment.environment.name}.${azurerm_container_app_environment.environment.default_domain}"
        N8N_DISABLE_TELEMETRY = "true"
        N8N_TELEMETRY_ENABLED = "false"
        N8N_RUNNERS_ENABLED = "true"
      }
      ingress = {
        external_enabled = true
        target_port     = 5678
        allow_insecure  = false
      }
    }
    
    # windmill_server = {
    #   name        = "windmill-server"
    #   image_name  = "ghcr.io/windmill-labs/windmill"
    #   image_tag   = "1.200.0"
    #   cpu         = 1.0
    #   memory      = "2Gi"
    #   port        = 8000
    #   env_vars = {
    #     DATABASE_URL = "postgres://langflow:${var.postgres_password}@${azurerm_postgresql_flexible_server.postgres.fqdn}:5432/langflow?sslmode=require&search_path=windmill"
    #     MODE = "server"
    #     BASE_URL = "https://windmill-server-${azurerm_container_app_environment.environment.name}.${azurerm_container_app_environment.environment.default_domain}"
    #     WM_SECRET = var.windmill_secret
    #     WM_WORKSPACE = "default"
    #     WM_TOKEN_SECRET = var.windmill_token_secret
    #   }
    #   ingress = {
    #     external_enabled = true
    #     target_port     = 8000
    #     allow_insecure  = false
    #   }
    # }
    
    # windmill_worker = {
    #   name        = "windmill-worker"
    #   image_name  = "ghcr.io/windmill-labs/windmill"
    #   image_tag   = "1.200.0"
    #   cpu         = 1.0
    #   memory      = "2Gi"
    #   port        = 8000
    #   env_vars = {
    #     DATABASE_URL = "postgres://langflow:${var.postgres_password}@${azurerm_postgresql_flexible_server.postgres.fqdn}:5432/langflow?sslmode=require&search_path=windmill"
    #     MODE = "worker"
    #     WM_SECRET = var.windmill_secret
    #     WM_WORKSPACE = "default"
    #     WM_CONCURRENCY = "2"
    #   }
    #   ingress = {
    #     external_enabled = false  # Worker não precisa ser exposto
    #     target_port     = 8000
    #     allow_insecure  = true
    #   }
    # }
  }
}

# Criar Container Apps para cada aplicação definida
resource "azurerm_container_app" "apps" {
  for_each = local.apps

  name                         = each.value.name
  container_app_environment_id = azurerm_container_app_environment.environment.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"



  template {
    container {
      name   = each.value.name
      image  = each.value.name == "postgres" || each.value.name == "langflow" || each.value.name == "n8n" || each.value.name == "windmill-server" || each.value.name == "windmill-worker" ? "${each.value.image_name}:${each.value.image_tag}" : "${azurerm_container_registry.acr.login_server}/${each.value.image_name}:${each.value.image_tag}"
      cpu    = each.value.cpu
      memory = each.value.memory

      # Adicionar variáveis de ambiente dinamicamente
      dynamic "env" {
        for_each = each.value.env_vars
        content {
          name  = env.key
          value = env.value
        }
      }

      # Configurar volumes persistentes
      dynamic "volume_mounts" {
        for_each = each.value.name == "langflow" ? [1] : []
        content {
          name = "langflow-data"
          path = "/app/langflow"
        }
      }

      dynamic "volume_mounts" {
        for_each = each.value.name == "n8n" ? [1] : []
        content {
          name = "n8n-data"
          path = "/home/node/.n8n"
        }
      }

      dynamic "volume_mounts" {
        for_each = each.value.name == "windmill-server" ? [1] : []
        content {
          name = "windmill-data"
          path = "/app/data"
        }
      }
    }

    # Configurar volumes
    dynamic "volume" {
      for_each = each.value.name == "langflow" ? [1] : []
      content {
        name         = "langflow-data"
        storage_type = "AzureFile"
        storage_name = azurerm_container_app_environment_storage.langflow_storage.name
      }
    }

    dynamic "volume" {
      for_each = each.value.name == "n8n" ? [1] : []
      content {
        name         = "n8n-data"
        storage_type = "AzureFile"
        storage_name = azurerm_container_app_environment_storage.n8n_storage.name
      }
    }

    dynamic "volume" {
      for_each = each.value.name == "windmill-server" ? [1] : []
      content {
        name         = "windmill-data"
        storage_type = "AzureFile"
        storage_name = azurerm_container_app_environment_storage.windmill_storage.name
      }
    }



  }

  # Configurar ingress apenas se external_enabled for true
  dynamic "ingress" {
    for_each = each.value.ingress.external_enabled ? [1] : []
    content {
      allow_insecure_connections = each.value.ingress.allow_insecure
      external_enabled          = true
      target_port               = each.value.ingress.target_port
      transport                 = "auto"
      
      traffic_weight {
        percentage      = 100
        latest_revision = true
      }
    }
  }

  tags = merge(var.tags, {
    AppName = each.value.name
    AppType = each.value.ingress.external_enabled ? "Public" : "Internal"
  })
}

# Outputs para cada aplicação
output "app_urls" {
  description = "URLs das aplicações deployadas"
  value = {
    for app_name, app in azurerm_container_app.apps : app_name => {
      name = app.name
      url  = length(app.ingress) > 0 ? app.ingress[0].fqdn : "Internal"
      type = local.apps[app_name].ingress.external_enabled ? "Public" : "Internal"
    }
  }
}

output "app_details" {
  description = "Detalhes completos das aplicações"
  value = {
    for app_name, app in azurerm_container_app.apps : app_name => {
      name         = app.name
      image        = "${azurerm_container_registry.acr.login_server}/${local.apps[app_name].image_name}:${local.apps[app_name].image_tag}"
      cpu          = local.apps[app_name].cpu
      memory       = local.apps[app_name].memory
      port         = local.apps[app_name].port
      external_url = length(app.ingress) > 0 ? app.ingress[0].fqdn : "Internal"
      has_ingress  = local.apps[app_name].ingress.external_enabled
    }
  }
}
