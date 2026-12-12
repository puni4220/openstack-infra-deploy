output "id" {
  value = openstack_networking_port_v2.this.id
}

output "fixed_ips" {
  value = openstack_networking_port_v2.this.all_fixed_ips
}
