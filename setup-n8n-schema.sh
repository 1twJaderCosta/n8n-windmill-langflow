#!/bin/bash

# Script para criar schema n8n no PostgreSQL

echo "🔧 Criando schema n8n no PostgreSQL..."

# Obter informações do PostgreSQL
POSTGRES_FQDN=$(terraform output -raw postgres_fqdn)

echo "📝 Conectando ao PostgreSQL: $POSTGRES_FQDN"

# Criar schema n8n
echo "🗂️ Criando schema n8n..."
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d langflow -c "CREATE SCHEMA IF NOT EXISTS n8n;"

# Conceder privilégios
echo "🔑 Configurando privilégios..."
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d langflow -c "GRANT ALL ON SCHEMA n8n TO langflow;"
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d langflow -c "ALTER DEFAULT PRIVILEGES IN SCHEMA n8n GRANT ALL ON TABLES TO langflow;"
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d langflow -c "ALTER DEFAULT PRIVILEGES IN SCHEMA n8n GRANT ALL ON SEQUENCES TO langflow;"

echo "✅ Schema n8n criado com sucesso!"
echo
echo "📊 Informações do schema:"
echo "  Database: langflow"
echo "  Schema: n8n"
echo "  Usuário: langflow"
echo "  Host: $POSTGRES_FQDN"
echo
echo "🚀 Agora o n8n deve conseguir criar suas tabelas no schema n8n!"
