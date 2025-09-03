#!/bin/bash

# Script para configurar autenticação automática do ACR
# Este script configura o ACR para permitir pull anônimo e aplica as configurações

set -e

echo "🔧 Configurando autenticação automática do ACR..."

# Obter informações do ACR
ACR_NAME=$(terraform output -raw acr_name 2>/dev/null || echo "acrcontainerappspresales")

echo "📋 Configurando ACR: $ACR_NAME"

# Configurar pull anônimo
echo "✅ Habilitando pull anônimo..."
az acr update --name $ACR_NAME --anonymous-pull-enabled true

# Configurar acesso público
echo "✅ Habilitando acesso público..."
az acr update --name $ACR_NAME --public-network-enabled true

# Verificar configuração
echo "📊 Verificando configuração do ACR..."
az acr show --name $ACR_NAME --query "{anonymousPullEnabled: anonymousPullEnabled, publicNetworkAccess: publicNetworkAccess}" --output table

echo "🎉 Configuração de autenticação concluída!"
echo "💡 Agora você pode executar: terraform apply"
