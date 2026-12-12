variable "environment" {
  type = string
}

variable "network_cidr" {
  type = string
}

variable "dns_nameservers" {
  type = list(string)
}

variable "external_network_id" {
  type = string
}

variable "image_name" {
  type = string
}

variable "flavor_name" {
  type = string
}

variable "worker_flavor_name" {
  type = string
}

variable "key_pair" {
  type = string
}
