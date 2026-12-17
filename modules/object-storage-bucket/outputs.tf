output "name" {
  description = "Nome do bucket."
  value       = oci_objectstorage_bucket.this.name
}

output "id" {
  description = "OCID do bucket."
  value       = oci_objectstorage_bucket.this.bucket_id
}

output "namespace" {
  description = "Namespace do Object Storage do tenancy."
  value       = local.namespace
}

output "compartment_id" {
  description = "OCID do compartment do bucket."
  value       = oci_objectstorage_bucket.this.compartment_id
}

output "storage_tier" {
  description = "Camada de armazenamento."
  value       = oci_objectstorage_bucket.this.storage_tier
}

output "access_type" {
  description = "Tipo de acesso público."
  value       = oci_objectstorage_bucket.this.access_type
}

output "etag" {
  description = "ETag do bucket."
  value       = oci_objectstorage_bucket.this.etag
}
