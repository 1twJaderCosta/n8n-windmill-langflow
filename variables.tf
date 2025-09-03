variable "resource_group_name" {
  description = "Nome do Resource Group"
  type        = string
  default     = "pre-sales"
}

variable "location" {
  description = "Localização dos recursos"
  type        = string
  default     = "East US 2"
}

variable "project_name" {
  description = "Nome do projeto"
  type        = string
  default     = "container-apps-pre-sales"
}

variable "acr_name" {
  description = "Nome do Azure Container Registry"
  type        = string
  default     = "acrcontainerappspresales"
}

variable "postgres_password" {
  description = "Senha do PostgreSQL"
  type        = string
  sensitive   = true
}

variable "langflow_superuser" {
  description = "Usuário superuser do Langflow"
  type        = string
  default     = "admin"
}

variable "langflow_superuser_password" {
  description = "Senha do superuser do Langflow"
  type        = string
  sensitive   = true
}

variable "langflow_secret_key" {
  description = "Chave secreta do Langflow"
  type        = string
  sensitive   = true
}

variable "n8n_admin_user" {
  description = "Usuário admin do n8n"
  type        = string
  default     = "admin"
}

variable "n8n_admin_password" {
  description = "Senha do admin do n8n"
  type        = string
  sensitive   = true
}

variable "windmill_secret" {
  description = "Secret do Windmill"
  type        = string
  sensitive   = true
}

variable "windmill_token_secret" {
  description = "Token secret do Windmill"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags para os recursos"
  type        = map(string)
  default = {
    Environment = "Production"
    Project     = "Container Apps Demo"
    ManagedBy   = "Terraform"
  }
}
