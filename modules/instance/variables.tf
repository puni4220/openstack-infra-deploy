variable "name" {
  type = string
}

variable "flavor_name" {
  type = string
}

variable "key_pair" {
  type = string
}

variable "port_id" {
  type = string
}

variable "boot_volume_id" {
  type = string
}

variable "data_volume_id" {
  type = string
  default = null
}

variable "availability_zone" {
  type = string
  default = null
}
