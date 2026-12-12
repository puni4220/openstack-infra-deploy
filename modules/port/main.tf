resource "openstack_networking_port_v2" "this" {
  name = var.name
  network_id = var.network_id
  security_group_ids = var.security_group_ids

  dynamic "fixed_ip" {
    for_each = var.ip_address == null ? [] : [1]
    content { 
      ip_address = var.ip_address
    }
  }

  dynamic "allowed_address_pairs" {
    for_each = var.allowed_address_pairs
    content {
      ip_address = allowed_address_pairs.value.ip_address
    }
  }
}
