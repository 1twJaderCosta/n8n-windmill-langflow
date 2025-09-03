#!/bin/bash

# Script para deploy do Langflow com Azure Database PostgreSQL
# Este script automatiza o deploy do Langflow + Azure PostgreSQL

set -e

echo "🚀 Deployando Langflow com Azure Database PostgreSQL..."

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_message() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Verificar pré-requisitos
print_step "Verificando pré-requisitos..."
if ! command -v terraform &> /dev/null; then
    print_error "Terraform não está instalado"
    exit 1
fi

if ! command -v az &> /dev/null; then
    print_error "Azure CLI não está instalado"
    exit 1
fi

# Verificar login no Azure
print_step "Verificando login no Azure..."
if ! az account show &> /dev/null; then
    print_warning "Fazendo login no Azure..."
    az login
fi

# Aplicar infraestrutura
print_step "Aplicando infraestrutura com Terraform..."
terraform init
terraform plan
terraform apply -auto-approve

# Obter informações do deploy
print_step "Obtendo informações do deploy..."

LANGFLOW_URL=$(terraform output -json app_urls | jq -r '.langflow.url')
N8N_URL=$(terraform output -json app_urls | jq -r '.n8n.url')
WINDMILL_URL=$(terraform output -json app_urls | jq -r '.windmill_server.url')
POSTGRES_FQDN=$(terraform output -raw postgres_fqdn)
STORAGE_ACCOUNT=$(terraform output -raw storage_account_name)

print_message "🎉 Deploy concluído com sucesso!"
echo
print_message "📊 Informações do Deploy:"
echo "  Langflow URL: https://$LANGFLOW_URL"
echo "  n8n URL: https://$N8N_URL"
echo "  Windmill URL: https://$WINDMILL_URL"
echo "  PostgreSQL Server: $POSTGRES_FQDN"
echo "  Storage Account: $STORAGE_ACCOUNT"
echo "  Langflow Data: /app/langflow (persistente)"
echo "  n8n Data: /home/node/.n8n (persistente)"
echo "  Windmill Data: /app/data (persistente)"
echo
print_message "🔗 Acesse o Langflow em: https://$LANGFLOW_URL"
echo
print_message "🔐 Credenciais do Langflow:"
echo "  Usuário: admin"
echo "  Senha: [HIDDEN]"
echo
print_message "🔐 Credenciais do n8n:"
echo "  Usuário: admin"
echo "  Senha: [HIDDEN]"
echo
print_message "🔐 Credenciais do Windmill:"
echo "  URL: https://$WINDMILL_URL"
echo "  Workspace: default"
echo "  Secret: [HIDDEN]"
echo
print_message "📝 Configurações do PostgreSQL:"
echo "  Host: $POSTGRES_FQDN"
echo "  Port: 5432"
echo "  Databases: langflow, n8n"
echo "  Username (langflow): langflow"
echo "  Password (langflow): [HIDDEN]"
echo "  Username (n8n): n8n"
echo "  Password (n8n): [HIDDEN]"
echo
print_message "💾 Dados persistentes:"
echo "  Langflow: Azure File Share (5GB)"
echo "  n8n: Azure File Share (5GB)"
echo "  Windmill: Azure File Share (5GB)"
echo "  PostgreSQL: Azure Database (32GB)"
echo
print_message "🚀 Langflow está pronto para uso!"
