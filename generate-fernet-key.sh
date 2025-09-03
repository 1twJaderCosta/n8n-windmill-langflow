#!/bin/bash

# Script para gerar chave Fernet válida para o Langflow
# A chave Fernet deve ter 32 bytes e ser base64 url-safe

echo "🔑 Gerando chave Fernet válida para o Langflow..."
echo

# Verificar se Python está instalado
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 não está instalado"
    exit 1
fi

# Verificar se cryptography está instalado
if ! python3 -c "import cryptography" &> /dev/null; then
    echo "📦 Instalando biblioteca cryptography..."
    pip3 install cryptography
fi

# Gerar chave Fernet
echo "🔐 Gerando chave Fernet..."
FERNET_KEY=$(python3 -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())")

echo "✅ Chave Fernet gerada com sucesso!"
echo
echo "🔑 Chave: $FERNET_KEY"
echo
echo "📝 Use esta chave na variável LANGFLOW_SECRET_KEY:"
echo "LANGFLOW_SECRET_KEY=$FERNET_KEY"
echo
echo "💡 Para aplicar no Terraform, atualize o arquivo apps.tf:"
echo "LANGFLOW_SECRET_KEY = \"$FERNET_KEY\""
