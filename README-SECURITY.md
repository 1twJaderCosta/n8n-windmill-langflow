# 🔒 Guia de Segurança

## ⚠️ Informações Importantes

Este repositório foi limpo para remover credenciais e informações sensíveis antes da publicação pública. **NUNCA** commite credenciais reais no controle de versão.

## 🛡️ Práticas de Segurança

### 1. Variáveis Sensíveis
- Todas as senhas e chaves secretas foram movidas para variáveis do Terraform
- Use o arquivo `terraform.tfvars.example` como template
- **NUNCA** commite o arquivo `terraform.tfvars` real

### 2. Arquivos Ignorados
O `.gitignore` está configurado para ignorar:
- `*.tfvars` (exceto o exemplo)
- `*.tfstate` e `*.tfstate.*`
- `.env` e `.env.local`
- Arquivos de IDE

### 3. Credenciais Removidas
As seguintes informações foram removidas/ocultadas:
- ✅ Senhas do PostgreSQL
- ✅ Senhas de admin do Langflow
- ✅ Senhas de admin do n8n
- ✅ Chaves secretas do Langflow
- ✅ Secrets do Windmill
- ✅ URLs específicas de produção
- ✅ Nomes de recursos específicos

## 🔧 Configuração Segura

### 1. Criar arquivo de variáveis
```bash
cp terraform.tfvars.example terraform.tfvars
```

### 2. Editar credenciais
Edite `terraform.tfvars` com suas credenciais reais:
```hcl
postgres_password = "sua-senha-forte-aqui"
langflow_superuser_password = "sua-senha-langflow"
# ... outras variáveis
```

### 3. Usar Azure Key Vault (Recomendado)
Para produção, considere usar Azure Key Vault:
```hcl
data "azurerm_key_vault_secret" "postgres_password" {
  name         = "postgres-password"
  key_vault_id = azurerm_key_vault.main.id
}
```

## 🚨 Checklist de Segurança

Antes de fazer commit:
- [ ] Verificar se não há credenciais hardcoded
- [ ] Verificar se `terraform.tfvars` está no `.gitignore`
- [ ] Verificar se arquivos de estado estão ignorados
- [ ] Testar com credenciais de exemplo
- [ ] Revisar logs e outputs por informações sensíveis

## 🔍 Verificação de Segurança

### Comando para verificar credenciais
```bash
# Verificar se há senhas hardcoded
grep -r "password\|secret\|key" . --exclude-dir=.terraform --exclude=*.tfstate*

# Verificar arquivos que podem conter credenciais
find . -name "*.tfvars" -not -name "*.example"
find . -name "*.env*"
```

## 📚 Recursos Adicionais

- [Terraform Security Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/security.html)
- [Azure Security Best Practices](https://docs.microsoft.com/en-us/azure/security/fundamentals/best-practices-and-patterns)
- [GitHub Security Best Practices](https://docs.github.com/en/github/security)

---

**Lembre-se:** Segurança é responsabilidade de todos! 🛡️
