variable "location" {
  description = "Azure region; confirm subscription availability before applying."
  type        = string
  default     = "southeastasia"
}

variable "vm_size" {
  description = "x86-64 VM SKU; the default is provisional."
  type        = string
  default     = "Standard_B2ls_v2"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to an existing SSH public key (.pub) on a trusted machine."
  type        = string
}

variable "ssh_source_cidr" {
  description = "Trusted administrator or Jenkins public IPv4 egress address, as a /32."
  type        = string
  validation {
    condition     = can(cidrnetmask(var.ssh_source_cidr)) && endswith(var.ssh_source_cidr, "/32")
    error_message = "Specify a single trusted public IPv4 address with /32."
  }
}
