data "oci_objectstorage_namespace" "this" {
  count          = var.namespace == "" ? 1 : 0
  compartment_id = var.compartment_id
}

locals {
  namespace = var.namespace != "" ? var.namespace : data.oci_objectstorage_namespace.this[0].namespace
}

resource "oci_objectstorage_bucket" "this" {
  compartment_id        = var.compartment_id
  namespace             = local.namespace
  name                  = var.name
  storage_tier          = var.storage_tier
  access_type           = var.access_type
  versioning            = var.versioning
  auto_tiering          = var.storage_tier == "Standard" ? var.auto_tiering : null
  object_events_enabled = var.object_events_enabled
  kms_key_id            = var.kms_key_id
  metadata              = length(var.metadata) > 0 ? var.metadata : null
  freeform_tags         = var.tags
  defined_tags          = var.defined_tags

  dynamic "retention_rules" {
    for_each = var.retention_rules
    content {
      display_name = retention_rules.value.display_name

      dynamic "duration" {
        for_each = retention_rules.value.duration != null ? [retention_rules.value.duration] : []
        content {
          time_amount = duration.value.time_amount
          time_unit   = duration.value.time_unit
        }
      }

      time_rule_locked = retention_rules.value.time_rule_locked
    }
  }
}

resource "oci_objectstorage_object_lifecycle_policy" "this" {
  count     = length(var.lifecycle_rules) > 0 ? 1 : 0
  namespace = local.namespace
  bucket    = oci_objectstorage_bucket.this.name

  dynamic "rules" {
    for_each = var.lifecycle_rules
    content {
      name        = rules.value.name
      action      = rules.value.action
      is_enabled  = rules.value.is_enabled
      time_amount = rules.value.time_amount
      time_unit   = rules.value.time_unit
      target      = rules.value.target

      dynamic "object_name_filter" {
        for_each = rules.value.prefix != null && rules.value.prefix != "" ? [rules.value.prefix] : []
        content {
          inclusion_patterns = ["${object_name_filter.value}*"]
        }
      }
    }
  }
}

resource "oci_objectstorage_replication_policy" "this" {
  count                   = var.replication != null ? 1 : 0
  namespace               = local.namespace
  bucket                  = oci_objectstorage_bucket.this.name
  name                    = var.replication.name
  destination_region_name = var.replication.destination_region_name
  destination_bucket_name = var.replication.destination_bucket_name
}
