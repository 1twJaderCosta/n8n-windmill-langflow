# Terraform - Múltiplas Azure Container Apps

Este projeto Terraform provisiona um Azure Container Registry (ACR) e múltiplas Container Apps com suporte a HTTPS no Azure.

## 🏗️ Arquitetura

```
📁 Projeto/
├── 📁 infra/                    # Configurações Terraform
│   ├── main.tf                  # Recursos principais (ACR, Environment)
│   ├── apps.tf                  # Configuração de múltiplas aplicações
│   ├── variables.tf             # Definição de variáveis
│   ├── terraform.tfvars         # Valores das variáveis
│   └── deploy-multi-apps.sh     # Script de deploy automatizado
├── 📁 apps/                     # Aplicações
│   ├── 📁 web-app/             # Aplicação web principal
│   ├── 📁 api-app/             # API RESTful
│   ├── 📁 worker-app/          # Processador de tarefas
│   └── 📁 dashboard-app/       # Dashboard de monitoramento
└── README.md                   # Este arquivo
```

## 🚀 Aplicações Incluídas

### 1. **Web App** (`web-app`)
- **Tecnologia**: Nginx + HTML/CSS/JS
- **Porta**: 80
- **CPU**: 0.5 cores
- **Memória**: 1Gi
- **Acesso**: Público com HTTPS

### 2. **API App** (`api-app`)
- **Tecnologia**: Node.js + Express
- **Porta**: 3000
- **CPU**: 1.0 cores
- **Memória**: 2Gi
- **Acesso**: Público com HTTPS
- **Endpoints**: `/api/users`, `/api/status`, `/health`

### 3. **Worker App** (`worker-app`)
- **Tecnologia**: Python + Flask
- **Porta**: 8080
- **CPU**: 0.25 cores
- **Memória**: 0.5Gi
- **Acesso**: Interno (sem ingress público)
- **Funcionalidade**: Processamento de tarefas em background

### 4. **Dashboard App** (`dashboard-app`)
- **Tecnologia**: Nginx + HTML/CSS/JS
- **Porta**: 80
- **CPU**: 0.75 cores
- **Memória**: 1.5Gi
- **Acesso**: Público com HTTPS
- **Funcionalidade**: Dashboard de monitoramento

## 📋 Pré-requisitos

1. **Azure CLI** instalado e configurado
2. **Terraform** versão >= 1.0
3. **Docker** (para build e push das imagens)
4. **jq** (para processamento JSON no script)
5. Acesso a uma subscription do Azure

## 🔒 Segurança

⚠️ **IMPORTANTE**: Este repositório foi limpo para remover credenciais sensíveis. Antes de usar:

1. Copie `terraform.tfvars.example` para `terraform.tfvars`
2. Configure suas credenciais no arquivo `terraform.tfvars`
3. **NUNCA** commite o arquivo `terraform.tfvars` real

Veja o [Guia de Segurança](README-SECURITY.md) para mais detalhes.

## 🛠️ Configuração Inicial

### 1. Login no Azure

```bash
az login
```

### 2. Definir a subscription (opcional)

```bash
az account set --subscription "SUA_SUBSCRIPTION_ID"
```

### 3. Navegar para a pasta infra

```bash
cd infra
```

## 🚀 Deploy Automatizado

### Opção 1: Script Automatizado (Recomendado)

```bash
cd infra
./deploy-multi-apps.sh
```

O script irá:
- ✅ Verificar pré-requisitos
- ✅ Fazer login no Azure
- ✅ Inicializar Terraform
- ✅ Aplicar infraestrutura
- ✅ Fazer login no ACR
- ✅ Build e push de todas as aplicações
- ✅ Mostrar URLs das aplicações

### Opção 2: Deploy Manual

```bash
cd infra

# Inicializar Terraform
terraform init

# Verificar plano
terraform plan

# Aplicar infraestrutura
terraform apply

# Login no ACR
az acr login --name $(terraform output -raw acr_login_server)

# Build e push das aplicações
docker build -t $(terraform output -raw acr_login_server)/web-app:latest ../apps/web-app/
docker build -t $(terraform output -raw acr_login_server)/api-app:latest ../apps/api-app/
docker build -t $(terraform output -raw acr_login_server)/worker-app:latest ../apps/worker-app/
docker build -t $(terraform output -raw acr_login_server)/dashboard-app:latest ../apps/dashboard-app/

docker push $(terraform output -raw acr_login_server)/web-app:latest
docker push $(terraform output -raw acr_login_server)/api-app:latest
docker push $(terraform output -raw acr_login_server)/worker-app:latest
docker push $(terraform output -raw acr_login_server)/dashboard-app:latest
```

## 📊 Monitoramento

Após o deploy, você terá acesso a:

- **Web App**: Interface principal da aplicação
- **API App**: Endpoints RESTful para dados
- **Worker App**: Processamento de tarefas (interno)
- **Dashboard App**: Monitoramento em tempo real

### Health Checks

Todas as aplicações incluem endpoints de health check:
- Web App: `https://[web-app-url]/health`
- API App: `https://[api-app-url]/health`
- Worker App: `https://[worker-app-url]/health`
- Dashboard App: `https://[dashboard-app-url]/health`

## 🔧 Configuração de Aplicações

### Adicionar Nova Aplicação

1. **Criar pasta da aplicação**:
   ```bash
   mkdir apps/nova-app
   ```

2. **Criar Dockerfile**:
   ```dockerfile
   FROM nginx:alpine
   COPY . /usr/share/nginx/html/
   EXPOSE 80
   CMD ["nginx", "-g", "daemon off;"]
   ```

3. **Adicionar configuração no `infra/apps.tf`**:
   ```hcl
   nova-app = {
     name        = "nova-app"
     image_name  = "nova-app"
     image_tag   = "latest"
     cpu         = 0.5
     memory      = "1Gi"
     port        = 80
     env_vars = {
       NODE_ENV = "production"
     }
     ingress = {
       external_enabled = true
       target_port     = 80
       allow_insecure  = false
     }
   }
   ```

4. **Executar deploy**:
   ```bash
   cd infra
   ./deploy-multi-apps.sh
   ```

### Modificar Aplicação Existente

1. **Editar código** em `apps/[app-name]/`
2. **Rebuild da imagem**:
   ```bash
   docker build -t [acr-server]/[app-name]:latest apps/[app-name]/
   docker push [acr-server]/[app-name]:latest
   ```

## 🔒 Segurança

- ✅ HTTPS habilitado para todas as aplicações públicas
- ✅ Conexões inseguras desabilitadas
- ✅ ACR com admin habilitado para facilitar push
- ✅ Tags organizacionais em todos os recursos
- ✅ Log Analytics para monitoramento

## 📈 Escalabilidade

- **Auto-scaling**: Configurado automaticamente pelo Azure Container Apps
- **Múltiplas réplicas**: Suporte a scaling horizontal
- **Load balancing**: Distribuição automática de tráfego
- **Health checks**: Monitoramento de saúde das aplicações

## 🗑️ Limpeza

Para destruir toda a infraestrutura:

```bash
cd infra
terraform destroy
```

## 📝 Outputs

Após o deploy, você terá acesso aos seguintes outputs:

```bash
# URLs das aplicações
terraform output app_urls

# Detalhes completos
terraform output app_details

# Informações do ACR
terraform output acr_login_server
```

## 🐛 Troubleshooting

### Erro de nome único do ACR
Altere o valor em `infra/terraform.tfvars`:
```hcl
acr_name = "acrcontainerappsdemo123"
```

### Erro de região
Altere para uma região suportada:
```hcl
location = "East US"
```

### Aplicação não aparece
Verifique se o Dockerfile existe em `apps/[app-name]/Dockerfile`

### Erro de build
Verifique se todas as dependências estão instaladas:
```bash
# Para Node.js
npm install

# Para Python
pip install -r requirements.txt
```

## 🤝 Contribuição

1. Faça um fork do projeto
2. Crie uma branch para sua feature
3. Commit suas mudanças
4. Push para a branch
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo LICENSE para mais detalhes.


# 🚀 Container Apps Demo - Informações do Ambiente

## 📋 Resumo do Ambiente

**Resource Group:** `[RESOURCE_GROUP_NAME]`  
**Location:** `[LOCATION]`  
**PostgreSQL Server:** `[POSTGRES_SERVER_NAME].postgres.database.azure.com`  
**Container Registry:** `[ACR_NAME].azurecr.io`

## 🏗️ Infraestrutura Deployada

### 📦 Container Apps
- **Langflow** - Interface de desenvolvimento para LLMs
- **n8n** - Plataforma de automação de workflows
- **Windmill Server** - Servidor de automação e orquestração
- **Windmill Worker** - Worker para processamento de jobs
- **MCP DuckDuckGo** - Conector para busca

### 🗄️ Banco de Dados PostgreSQL
**Servidor:** `[POSTGRES_SERVER_NAME].postgres.database.azure.com`

#### Databases Separados:
- **`langflow`** - Database exclusivo para Langflow
- **`n8n`** - Database exclusivo para n8n  
- **`windmill`** - Database exclusivo para Windmill (com extensão uuid-ossp habilitada)

### 💾 Storage
- **Storage Account:** `[STORAGE_ACCOUNT_NAME]`
- **File Shares:**
  - `langflow-data` - Dados persistentes do Langflow
  - `n8n-data` - Dados persistentes do n8n
  - `windmill-data` - Dados persistentes do Windmill

## 🌐 URLs de Acesso

| Aplicação | URL | Status |
|-----------|-----|--------|
| **Langflow** | https://langflow.[ENVIRONMENT_NAME].[LOCATION].azurecontainerapps.io | ✅ Funcionando |
| **n8n** | https://n8n.[ENVIRONMENT_NAME].[LOCATION].azurecontainerapps.io | ✅ Funcionando |
| **Windmill** | https://windmill-server.[ENVIRONMENT_NAME].[LOCATION].azurecontainerapps.io | ✅ Funcionando |
| **MCP DuckDuckGo** | https://mcp-duckduckgo.[ENVIRONMENT_NAME].[LOCATION].azurecontainerapps.io | ✅ Funcionando |

## 🔑 Credenciais de Acesso

### Langflow
- **URL:** https://langflow.[ENVIRONMENT_NAME].[LOCATION].azurecontainerapps.io
- **Superuser:** `admin`
- **Senha:** `[HIDDEN]`
- **Database:** `langflow`

### n8n
- **URL:** https://n8n.[ENVIRONMENT_NAME].[LOCATION].azurecontainerapps.io
- **Usuário:** `admin`
- **Senha:** `[HIDDEN]`
- **Database:** `n8n`

### Windmill
- **URL:** https://windmill-server.[ENVIRONMENT_NAME].[LOCATION].azurecontainerapps.io
- **Usuário:** `admin@windmill.dev`
- **Senha:** Criada automaticamente no primeiro acesso
- **Database:** `windmill` (com extensão uuid-ossp)

## 🔧 Configurações Especiais

### PostgreSQL Extensions
- **uuid-ossp:** Habilitada no database `windmill` para suporte ao Windmill

### Database Connections
- **Langflow:** `postgresql://langflow:[POSTGRES_PASSWORD]@[POSTGRES_SERVER_NAME].postgres.database.azure.com:5432/langflow`
- **n8n:** `postgresql://langflow:[POSTGRES_PASSWORD]@[POSTGRES_SERVER_NAME].postgres.database.azure.com:5432/n8n`
- **Windmill:** `postgresql://langflow:[POSTGRES_PASSWORD]@[POSTGRES_SERVER_NAME].postgres.database.azure.com:5432/windmill`

## 📊 Status Atual

✅ **Todas as aplicações estão funcionando corretamente**  
✅ **Databases separados configurados**  
✅ **Extensões PostgreSQL habilitadas**  
✅ **Storage persistente configurado**  
✅ **SSL habilitado em todas as conexões**

## 🛠️ Comandos Úteis

### Verificar Status
```bash
az containerapp list --resource-group pre-sales --query "[].{name:name, runningState:properties.runningState}"
```

### Ver Logs
```bash
# Langflow
az containerapp logs show --name langflow --resource-group pre-sales --follow

# n8n
az containerapp logs show --name n8n --resource-group pre-sales --follow

# Windmill
az containerapp logs show --name windmill-server --resource-group pre-sales --follow
```

### Reiniciar Aplicação
```bash
az containerapp restart --name <app-name> --resource-group pre-sales
```

## 💰 Custos Estimados

- **Container Apps:** ~$50-80/mês (dependendo do uso)
- **PostgreSQL Flexible Server:** ~$30-50/mês
- **Storage Account:** ~$5-10/mês
- **Container Registry:** ~$5-10/mês
- **Total Estimado:** ~$90-150/mês

## 🔄 Próximos Passos

1. **Monitoramento:** Configurar Azure Monitor e alertas
2. **Backup:** Configurar backup automático dos databases
3. **Segurança:** Implementar Azure Key Vault para secrets
4. **Escalabilidade:** Configurar auto-scaling baseado em métricas
5. **CI/CD:** Implementar pipeline de deploy automático

---

**Última Atualização:** 16/08/2025  
**Versão:** 2.0 (Databases Separados)  
**Status:** ✅ Produção