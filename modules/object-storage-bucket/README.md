# Módulo `object-storage-bucket` (Oracle Cloud Infrastructure)

Bucket do **OCI Object Storage** com os padrões do console: camada Standard, sem acesso público, versionamento desativado, auto-tiering desativado e criptografia com chaves gerenciadas pela Oracle.

## Uso mínimo

```hcl
module "bucket" {
  source = "git::https://github.com/dbittar/terraform-modules-oci.git//modules/object-storage-bucket?ref=v1.0.0"

  name           = "meuprojeto-dev-dados"
  compartment_id = "ocid1.compartment.oc1..aaaa..."
}
```

O namespace do tenancy é descoberto sozinho (`data.oci_objectstorage_namespace`). Se a chave não puder lê-lo, informe `namespace = "..."`.

## Variáveis

| Variável | Padrão | Descrição |
|----------|--------|-----------|
| `name` | (obrigatória) | Nome do bucket, único no namespace |
| `compartment_id` | (obrigatória) | OCID do compartment |
| `namespace` | `""` | Namespace do Object Storage; vazio = automático |
| `storage_tier` | `Standard` | `Standard` ou `Archive` (não muda depois) |
| `access_type` | `NoPublicAccess` | `NoPublicAccess`, `ObjectRead`, `ObjectReadWithoutList` |
| `versioning` | `Disabled` | `Disabled` ou `Enabled` |
| `auto_tiering` | `Disabled` | `Disabled` ou `InfrequentAccess` (só na camada Standard) |
| `object_events_enabled` | `false` | Emite eventos do serviço Events |
| `kms_key_id` | `null` | OCID de uma chave do Vault; vazio = chave da Oracle |
| `metadata` | `{}` | Metadados livres |
| `lifecycle_rules` | `[]` | Mover para Archive / Infrequent Access ou excluir após N dias |
| `retention_rules` | `[]` | Retenção de objetos (impede alterar/excluir por um período) |
| `replication` | `null` | Replicação para outra região (exige `versioning = "Enabled"`) |
| `tags` / `defined_tags` | `{}` / `null` | Freeform e defined tags |

## Exemplos

Ciclo de vida (Infrequent Access aos 30 dias, Archive aos 90, exclusão aos 365):

```hcl
lifecycle_rules = [
  { name = "ia-30d",      action = "INFREQUENT_ACCESS", time_amount = 30 },
  { name = "archive-90d", action = "ARCHIVE",           time_amount = 90 },
  { name = "delete-1y",   action = "DELETE",            time_amount = 365 },
]
```

Replicação (requer versionamento e a policy de serviço do Object Storage na região de origem):

```hcl
versioning  = "Enabled"
replication = { name = "dr", destination_region_name = "us-ashburn-1", destination_bucket_name = "meuprojeto-dr" }
```

## Saídas

`name`, `id` (OCID), `namespace`, `compartment_id`, `storage_tier`, `access_type`, `etag`.

## Observações

- O OCI **não tem "force destroy"**: um bucket com objetos não pode ser destruído; esvazie-o antes.
- `storage_tier` não pode ser alterado depois da criação.
- Requisitos: Terraform >= 1.5 e provider `oracle/oci` >= 5.0, < 8.0.
