#!/bin/bash

# Script para habilitar extensão uuid-ossp no PostgreSQL
# Necessária para o Windmill funcionar corretamente

set -e

echo "🔧 Habilitando extensão uuid-ossp no PostgreSQL..."

# Configurações do banco
DB_HOST="$POSTGRES_FQDN"
DB_USER="langflow"
DB_PASS="$POSTGRES_PASSWORD"
DB_NAME="langflow"

echo "📝 Conectando ao PostgreSQL: $DB_HOST"
echo "🗂️ Habilitando extensão uuid-ossp..."

# Comando SQL para criar a extensão
SQL_COMMAND="CREATE EXTENSION IF NOT EXISTS \"uuid-ossp\";"

# Executar comando SQL usando docker (se disponível)
if command -v docker &> /dev/null; then
    echo "🐳 Usando Docker para executar comando SQL..."
    docker run --rm postgres:15 psql "postgresql://$DB_USER:$DB_PASS@$DB_HOST:5432/$DB_NAME?sslmode=require" -c "$SQL_COMMAND"
else
    echo "❌ Docker não encontrado. Por favor, execute manualmente:"
    echo "psql \"postgresql://$DB_USER:$DB_PASS@$DB_HOST:5432/$DB_NAME?sslmode=require\" -c \"$SQL_COMMAND\""
    exit 1
fi

echo "✅ Extensão uuid-ossp habilitada com sucesso!"
echo ""
echo "📊 Informações:"
echo "  Database: $DB_NAME"
echo "  Host: $DB_HOST"
echo "  Usuário: $DB_USER"
echo ""
echo "🚀 Agora o Windmill deve conseguir criar suas tabelas!"
