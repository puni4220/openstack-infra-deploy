output "network_id" {
  value = module.network.network_id
}

output "subnet_id" {
  value = module.network.subnet_id
}

output "router_id" {
  value = module.network.router_id
}

output "secgroup_id" {
  value = module.sg_all.secgroup_id
}

output "boot_volume_ids" {
  value = {
    for name, volume in module.boot_volumes :
    name => volume.id
  }
}

output "data_volume_ids" {
  value = {
    for name, volume in module.data_volumes :
    name => volume.id
  }
}

output "floating_ip" {
  value = openstack_networking_floatingip_v2.fip.address
}
