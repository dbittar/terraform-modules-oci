# terraform-modules-oci

Repositório de módulos Terraform reutilizáveis para Oracle Cloud Infrastructure (OCI).

## Módulos

| Módulo | Descrição |
|--------|-----------|
| [object-storage-bucket](modules/object-storage-bucket) | Bucket do Object Storage com ciclo de vida, retenção, replicação e criptografia opcional |

## Como consumir

Referencie o módulo por tag Git (versões imutáveis):

```hcl
module "bucket" {
  source = "git::https://github.com/dbittar/terraform-modules-oci.git//modules/object-storage-bucket?ref=v1.0.0"

  name           = "meu-bucket"
  compartment_id = var.compartment_id
}
```

## Versionamento

Siga [SemVer](https://semver.org/lang/pt-BR/) e publique tags (`v1.0.0`, ...):

```bash
git tag v1.0.0
git push origin v1.0.0
```
