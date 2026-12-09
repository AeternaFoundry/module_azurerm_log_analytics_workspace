variable "log_analytics_workspaces" {
  description = <<EOT
Map of log_analytics_workspaces, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - allow_resource_only_permissions
    - cmk_for_query_forced
    - daily_quota_gb
    - data_collection_rule_id
    - immediate_data_purge_on_30_days_enabled
    - internet_ingestion_access_type
    - internet_query_access_type
    - local_authentication_enabled
    - reservation_capacity_in_gb_per_day
    - retention_in_days
    - sku
    - tags
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                                = string
    name                                    = string
    resource_group_name                     = string
    allow_resource_only_permissions         = optional(bool)
    cmk_for_query_forced                    = optional(bool)
    daily_quota_gb                          = optional(number)
    data_collection_rule_id                 = optional(string)
    immediate_data_purge_on_30_days_enabled = optional(bool)
    internet_ingestion_access_type          = optional(string)
    internet_query_access_type              = optional(string)
    local_authentication_enabled            = optional(bool)
    reservation_capacity_in_gb_per_day      = optional(number)
    retention_in_days                       = optional(number)
    sku                                     = optional(string)
    tags                                    = optional(map(string))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        (can(regex("^[A-Za-z0-9][A-Za-z0-9-]+[A-Za-z0-9]$", v.name))) && (length(v.name) >= 4 && length(v.name) <= 63)
      )
    ])
    error_message = "all of: can only contain alphabet, number, and '-' character, and cannot use '-' as the start and end of the name; must be between 4 and 63 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: UserAssigned, SystemAssigned"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        v.internet_ingestion_access_type == null || (contains(["Disabled", "Enabled", "SecuredByPerimeter"], v.internet_ingestion_access_type))
      )
    ])
    error_message = "must be one of: Disabled, Enabled, SecuredByPerimeter"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        v.internet_query_access_type == null || (contains(["Disabled", "Enabled", "SecuredByPerimeter"], v.internet_query_access_type))
      )
    ])
    error_message = "must be one of: Disabled, Enabled, SecuredByPerimeter"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        v.sku == null || (contains(["PerGB2018", "PerNode", "Premium", "Standalone", "Standard", "CapacityReservation", "LACluster", "Unlimited"], v.sku))
      )
    ])
    error_message = "must be one of: PerGB2018, PerNode, Premium, Standalone, Standard, CapacityReservation, LACluster, Unlimited"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        v.reservation_capacity_in_gb_per_day == null || (contains([50, 100, 200, 300, 400, 500, 1000, 2000, 5000, 10000, 25000, 50000], v.reservation_capacity_in_gb_per_day))
      )
    ])
    error_message = "must be one of: 50, 100, 200, 300, 400, 500, 1000, 2000, 5000, 10000, 25000, 50000"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        v.retention_in_days == null || (v.retention_in_days >= 30 && v.retention_in_days <= 730)
      )
    ])
    error_message = "must be between 30 and 730"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        v.daily_quota_gb == null || (v.daily_quota_gb >= -1.0)
      )
    ])
    error_message = "must be at least -1.0"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 8 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

