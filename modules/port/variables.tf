variable "name" {
  type = string
}

variable "network_id" {
  type = string
}

variable "security_group_ids" {
  type = list(string)
}

variable "ip_address" {
  type = string
  default = null
}

variable "allowed_address_pairs" {
  type = list(object({ip_address = string}))
  default = []
}
