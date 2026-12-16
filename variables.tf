variable "capacity_reservations" {
  description = <<EOT
Map of capacity_reservations, attributes below
Required:
    - capacity_reservation_group_id
    - name
    - sku (block):
        - capacity (required)
        - name (required)
Optional:
    - tags
    - zone
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    capacity_reservation_group_id = string
    name                          = string
    tags                          = optional(map(string))
    zone                          = optional(string)
    sku = object({
      capacity = number
      name     = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.capacity_reservations : (
        can(regex("^[^_\\W]([\\w-._]{0,78}[\\w_])?$", v.name))
      )
    ])
    error_message = "The Capacity Reservation Name must be between 1 and 80 characters long. It cannot contain special characters \\/\"[]:|<>+=;,?*@&, whitespace, or begin with '_' or end with '.' or '-'"
  }
  validation {
    condition = alltrue([
      for k, v in var.capacity_reservations : (
        can(regex("^(/[^/]+/[^/]+)+$", v.capacity_reservation_group_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.capacity_reservations : (
        v.zone == null || (length(v.zone) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.capacity_reservations : (
        length(v.sku.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.capacity_reservations : (
        v.sku.capacity >= 0
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.capacity_reservations : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

