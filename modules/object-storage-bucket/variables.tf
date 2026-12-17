###############################################################################
# Identificação
###############################################################################
variable "name" {
  description = "Nome do bucket (único dentro do namespace do tenancy, 1 a 256 caracteres, sem /)."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9._-]{1,256}$", var.name))
    error_message = "Use de 1 a 256 caracteres: letras, números, ponto, hífen e underscore."
  }
}

variable "compartment_id" {
  description = "OCID do compartment onde o bucket será criado."
  type        = string

  validation {
    condition     = can(regex("^ocid1\\.(compartment|tenancy)\\.", var.compartment_id))
    error_message = "Informe o OCID de um compartment (ocid1.compartment...) ou do tenancy (ocid1.tenancy...)."
  }
}

variable "namespace" {
  description = "Namespace do Object Storage do tenancy. Vazio = descoberto automaticamente."
  type        = string
  default     = ""
}

###############################################################################
# Configurações do bucket (padrões do console da OCI)
###############################################################################
variable "storage_tier" {
  description = "Camada de armazenamento: Standard (padrão) ou Archive. Não pode ser alterada depois."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Archive"], var.storage_tier)
    error_message = "storage_tier deve ser Standard ou Archive."
  }
}

variable "access_type" {
  description = "Acesso público: NoPublicAccess (padrão), ObjectRead ou ObjectReadWithoutList."
  type        = string
  default     = "NoPublicAccess"

  validation {
    condition     = contains(["NoPublicAccess", "ObjectRead", "ObjectReadWithoutList"], var.access_type)
    error_message = "access_type deve ser NoPublicAccess, ObjectRead ou ObjectReadWithoutList."
  }
}

variable "versioning" {
  description = "Versionamento de objetos: Disabled (padrão) ou Enabled."
  type        = string
  default     = "Disabled"

  validation {
    condition     = contains(["Disabled", "Enabled"], var.versioning)
    error_message = "versioning deve ser Disabled ou Enabled."
  }
}

variable "auto_tiering" {
  description = "Auto-Tiering: Disabled (padrão) ou InfrequentAccess (move objetos pouco acessados para Infrequent Access). Só vale na camada Standard."
  type        = string
  default     = "Disabled"

  validation {
    condition     = contains(["Disabled", "InfrequentAccess"], var.auto_tiering)
    error_message = "auto_tiering deve ser Disabled ou InfrequentAccess."
  }
}

variable "object_events_enabled" {
  description = "Emite eventos do serviço Events para cada operação em objetos."
  type        = bool
  default     = false
}

variable "kms_key_id" {
  description = "OCID de uma chave do Vault (KMS) para criptografar o bucket. Vazio = chaves gerenciadas pela Oracle (padrão)."
  type        = string
  default     = null
}

variable "metadata" {
  description = "Metadados livres do bucket (mapa chave/valor)."
  type        = map(string)
  default     = {}
}

###############################################################################
# Ciclo de vida, retenção e replicação
###############################################################################
variable "lifecycle_rules" {
  description = "Regras de ciclo de vida: mover objetos para Archive / Infrequent Access ou excluí-los após N dias."
  type = list(object({
    name        = string
    action      = string                      # ARCHIVE, INFREQUENT_ACCESS, DELETE ou ABORT
    time_amount = number
    time_unit   = optional(string, "DAYS")    # DAYS ou YEARS
    target      = optional(string, "objects") # objects, previous-object-versions ou multipart-uploads
    is_enabled  = optional(bool, true)
    prefix      = optional(string)
  }))
  default = []

  validation {
    condition     = alltrue([for r in var.lifecycle_rules : contains(["ARCHIVE", "INFREQUENT_ACCESS", "DELETE", "ABORT"], r.action)])
    error_message = "action deve ser ARCHIVE, INFREQUENT_ACCESS, DELETE ou ABORT."
  }
}

variable "retention_rules" {
  description = "Regras de retenção (impedem alterar/excluir objetos por um período)."
  type = list(object({
    display_name = string
    duration = optional(object({
      time_amount = number
      time_unit   = string # DAYS ou YEARS
    }))
    time_rule_locked = optional(string) # data RFC3339: depois dela a regra não pode mais ser alterada
  }))
  default = []
}

variable "replication" {
  description = "Replicação para um bucket em outra região (o versionamento precisa estar Enabled)."
  type = object({
    name                    = string
    destination_region_name = string
    destination_bucket_name = string
  })
  default = null
}

###############################################################################
# Tags
###############################################################################
variable "tags" {
  description = "Freeform tags do bucket."
  type        = map(string)
  default     = {}
}

variable "defined_tags" {
  description = "Defined tags (namespace.chave => valor), opcional."
  type        = map(string)
  default     = null
}
