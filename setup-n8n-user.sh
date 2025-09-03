#!/bin/bash

# Script para configurar usuário n8n no PostgreSQL

echo "🔧 Configurando usuário n8n no PostgreSQL..."

# Obter informações do PostgreSQL
POSTGRES_FQDN=$(terraform output -raw postgres_fqdn)

echo "📝 Conectando ao PostgreSQL: $POSTGRES_FQDN"

# Executar script SQL
echo "🔑 Criando usuário n8n..."
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d postgres -f create-n8n-user.sql

echo "✅ Usuário n8n configurado com sucesso!"
echo
echo "📊 Informações do usuário n8n:"
echo "  Usuário: n8n"
echo "  Senha: N8nPass2024!"
echo "  Database: n8n"
echo "  Host: $POSTGRES_FQDN"
echo
echo "🚀 Agora o n8n deve conseguir conectar ao banco!"
