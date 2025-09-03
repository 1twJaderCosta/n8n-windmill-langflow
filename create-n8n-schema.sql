-- Script para criar schema n8n no PostgreSQL
-- Execute este script no banco de dados

-- Conectar ao database langflow
\c langflow;

-- Criar schema n8n
CREATE SCHEMA IF NOT EXISTS n8n;

-- Conceder privilégios no schema n8n para o usuário langflow
GRANT ALL ON SCHEMA n8n TO langflow;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA n8n TO langflow;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA n8n TO langflow;

-- Configurar privilégios para tabelas futuras no schema n8n
ALTER DEFAULT PRIVILEGES IN SCHEMA n8n GRANT ALL ON TABLES TO langflow;
ALTER DEFAULT PRIVILEGES IN SCHEMA n8n GRANT ALL ON SEQUENCES TO langflow;
