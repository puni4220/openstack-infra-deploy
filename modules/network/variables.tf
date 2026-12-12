variable "name" {
  type = string
}

variable "network_cidr" {
  type = string
}

variable "dns_nameservers" {
  type = list(string)
  default = [
    "10.239.0.84",
    "8.8.8.8"
  ]
}

variable "external_network_id" {
 type = string
}
