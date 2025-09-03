#!/bin/bash

# Script para criar schema windmill no PostgreSQL

echo "🔧 Criando schema windmill no PostgreSQL..."

# Obter informações do PostgreSQL
POSTGRES_FQDN=$(terraform output -raw postgres_fqdn)

echo "📝 Conectando ao PostgreSQL: $POSTGRES_FQDN"

# Criar schema windmill
echo "🗂️ Criando schema windmill..."
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d langflow -c "CREATE SCHEMA IF NOT EXISTS windmill;"

# Conceder privilégios
echo "🔑 Configurando privilégios..."
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d langflow -c "GRANT ALL ON SCHEMA windmill TO langflow;"
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d langflow -c "ALTER DEFAULT PRIVILEGES IN SCHEMA windmill GRANT ALL ON TABLES TO langflow;"
PGPASSWORD="$POSTGRES_PASSWORD" psql -h $POSTGRES_FQDN -U langflow -d langflow -c "ALTER DEFAULT PRIVILEGES IN SCHEMA windmill GRANT ALL ON SEQUENCES TO langflow;"

echo "✅ Schema windmill criado com sucesso!"
echo
echo "📊 Informações do schema:"
echo "  Database: langflow"
echo "  Schema: windmill"
echo "  Usuário: langflow"
echo "  Host: $POSTGRES_FQDN"
echo
echo "🚀 Agora o Windmill deve conseguir criar suas tabelas no schema windmill!"
