# 🚀 Langflow + n8n + Windmill + PostgreSQL no Azure Container Apps

Este projeto provisiona o Langflow, n8n e Windmill com PostgreSQL no Azure usando Terraform.

## 📋 Arquitetura

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Langflow      │    │ Azure Container  │    │ Azure Database  │
│   Container App │◄──►│ Apps Environment │◄──►│ for PostgreSQL  │
│   (Port 7860)   │    │                  │    │ Flexible Server │
└─────────────────┘    └──────────────────┘    └─────────────────┘
        │                                              │
        │                                              │
        ▼                                              │
┌─────────────────┐                                    │
│   n8n           │                                    │
│   Container App │◄───────────────────────────────────┘
│   (Port 5678)   │
└─────────────────┘                                    │
        │                                              │
        │                                              │
        ▼                                              │
┌─────────────────┐                                    │
│   Windmill      │                                    │
│   Server        │◄───────────────────────────────────┘
│   (Port 8000)   │
└─────────────────┘
        │
        ▼
┌─────────────────┐
│ Azure File      │
│ Shares          │
│ (Persistente)   │
└─────────────────┘
```

## 🎯 Recursos Provisionados

- **Azure Container Registry**: Para armazenar imagens Docker
- **Azure Storage Account**: Para volumes persistentes
- **Azure Database for PostgreSQL**: Banco de dados gerenciado
- **Container Apps Environment**: Ambiente para executar aplicações
- **Langflow Container App**: Aplicação de IA/ML
- **n8n Container App**: Aplicação de automação
- **Windmill Server**: Aplicação de automação e workflows
- **Windmill Worker**: Worker para executar jobs
- **Log Analytics**: Monitoramento e logs

## 🚀 Deploy Rápido

### Opção 1: Script Automatizado (Recomendado)

```bash
cd infra
./deploy-apps.sh
```

### Opção 2: Deploy Manual

```bash
cd infra

# Inicializar Terraform
terraform init

# Verificar plano
terraform plan

# Aplicar infraestrutura
terraform apply
```

## 📊 Configurações

### Langflow
- **Imagem**: `langflowai/langflow:latest`
- **Porta**: 7860
- **CPU**: 1.0 cores
- **Memória**: 2Gi
- **URL**: `https://[langflow-fqdn]`
- **Usuário**: admin
- **Senha**: [HIDDEN]

### n8n
- **Imagem**: n8nio/n8n:latest
- **CPU**: 1.0 cores
- **Memória**: 2Gi
- **Porta**: 5678
- **URL**: `https://[n8n-fqdn]`
- **Usuário**: admin
- **Senha**: [HIDDEN]
- **Database**: langflow
- **Schema**: n8n
- **Storage**: Azure File Share (5GB)

### Windmill
- **Imagem**: ghcr.io/windmill-labs/windmill:main
- **CPU**: 1.0 cores (Server + Worker)
- **Memória**: 2Gi (Server + Worker)
- **Porta**: 8000
- **URL**: `https://[windmill-fqdn]`
- **Workspace**: default
- **Secret**: [HIDDEN]
- **Database**: langflow
- **Schema**: windmill
- **Storage**: Azure File Share (5GB)

### PostgreSQL (Azure Database)
- **Versão**: 16
- **SKU**: B_Standard_B1ms
- **Storage**: 32GB
- **Database**: langflow
- **Schemas**: public (langflow), n8n, windmill
- **Usuário**: langflow
- **Senha**: [HIDDEN]

## 🔧 Variáveis de Ambiente do Langflow

```bash
LANGFLOW_DATABASE_URL=postgresql://langflow:[POSTGRES_PASSWORD]@[postgres-fqdn]:5432/langflow
LANGFLOW_CONFIG_DIR=/app/langflow
LANGFLOW_HOST=0.0.0.0
PORT=7860
LANGFLOW_SAVE_DB_IN_CONFIG_DIR=true
LANGFLOW_AUTO_LOGIN=False
LANGFLOW_SUPERUSER=admin
LANGFLOW_SUPERUSER_PASSWORD=[LANGFLOW_SUPERUSER_PASSWORD]
LANGFLOW_SECRET_KEY=[LANGFLOW_SECRET_KEY]
LANGFLOW_NEW_USER_IS_ACTIVE=True
LANGFLOW_DISABLE_TELEMETRY=true
```

### 🔑 Chave Fernet (LANGFLOW_SECRET_KEY)

A chave Fernet é usada para criptografar segredos (API keys, etc.) no Langflow. Deve ser:
- 32 bytes em base64 url-safe
- Gerada usando a biblioteca `cryptography` do Python

Para gerar uma nova chave:
```bash
./generate-fernet-key.sh
```

## 🔗 Acesso

### Langflow
Após o deploy, acesse:
```
https://[langflow-container-app-fqdn]
```

### PostgreSQL (Container Público)
O PostgreSQL roda como container e é exposto externamente para conexão:
```bash
# Host (externo)
[postgres-fqdn]

# Porta
5432

# Database
langflow

# Usuário
langflow

# Senha
[POSTGRES_PASSWORD]
```

## 📈 Monitoramento

- **Logs**: Centralizados no Log Analytics Workspace
- **Métricas**: Disponíveis no Azure Portal
- **Health Checks**: Automáticos nas Container Apps

## 🔒 Segurança

- ✅ HTTPS habilitado para Langflow
- ✅ PostgreSQL com firewall configurado
- ✅ Senhas seguras configuradas
- ✅ Acesso restrito ao banco de dados

## 🛠️ Manutenção

### Atualizar Langflow
```bash
# Apenas atualizar a tag da imagem
terraform apply
```

### Backup dos Dados
```bash
# Os dados são persistidos em Azure File Shares
# Backup automático configurado no Azure Storage
az storage account show --name [storage-account-name]
```

### Logs
```bash
# Ver logs do Langflow
az containerapp logs show --name langflow --resource-group pre-sales
```

## 🗑️ Limpeza

Para destruir toda a infraestrutura:
```bash
cd infra
terraform destroy
```

## 📝 Troubleshooting

### Erro de conexão com PostgreSQL
1. Verificar se o container PostgreSQL está rodando
2. Verificar se as credenciais estão corretas
3. Verificar se o volume persistente está montado

### Langflow não inicia
1. Verificar logs da Container App
2. Verificar variáveis de ambiente
3. Verificar conectividade com PostgreSQL

### Erro de autenticação
1. Verificar se o ACR está configurado para pull anônimo
2. Verificar se a imagem existe no ACR

## 🎉 Próximos Passos

Após o deploy:
1. Acesse o Langflow na URL fornecida
2. Configure seus workflows
3. Conecte suas APIs e modelos
4. Comece a usar o Langflow!

---

**Nota**: Este é um ambiente de produção com PostgreSQL Docker e dados persistentes em Azure File Shares. Para desenvolvimento local, considere usar Docker Compose.
