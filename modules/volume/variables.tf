variable "name" {
  type = string
}

variable "size" {
  type = number
}

variable "image_id" {
  type = string
  default = null
}

variable "volume_type" {
  type = string
  default = "lvm-1"
}

variable "availability_zone" {
  type = string
  default = null
}
