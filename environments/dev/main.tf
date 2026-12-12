module "network" {
  source = "../../modules/network"

  name                = var.environment
  network_cidr        = var.network_cidr
  dns_nameservers     = var.dns_nameservers
  external_network_id = var.external_network_id
}

module "sg_all" {
  source = "../../modules/security-group"

  name = var.environment
}

module "vip_port" {
  source = "../../modules/port"

  name = "${var.environment}-vip-port"
  network_id = module.network.network_id
  security_group_ids = []
}

module "bastion_port" {
  source = "../../modules/port"

  name = "${var.environment}-bastion-port"
  network_id = module.network.network_id
  security_group_ids = []
}

module "ctlplane_ports" {
  source = "../../modules/port"

  for_each           = toset(["ctlplane01", "ctlplane02", "ctlplane03"])
  name               = "${var.environment}-${each.value}-port"
  network_id         = module.network.network_id
  security_group_ids = [module.sg_all.secgroup_id]
  allowed_address_pairs = [{ip_address = module.vip_port.fixed_ips[0]}]
}

module "worker_ports" {
  source = "../../modules/port"

  for_each           = toset(["worker01", "worker02"])
  name               = "${var.environment}-${each.value}-port"
  network_id         = module.network.network_id
  security_group_ids = [module.sg_all.secgroup_id]
}

/*
module "ports" {
  source = "../../modules/port"

  for_each           = toset(["bastion", "ctlplane01", "ctlplane02", "ctlplane03", "worker01", "worker02"])
  name               = "${var.environment}-${each.value}-port"
  network_id         = module.network.network_id
  security_group_ids = [module.sg_all.secgroup_id]
}
*/

data "openstack_images_image_v2" "ubuntu" {
  name        = var.image_name
  most_recent = true
}

module "boot_volumes" {
  source = "../../modules/volume"

  for_each = toset(["ctlplane01", "ctlplane02", "ctlplane03", "worker01", "worker02"])
  name     = "${var.environment}-${each.value}-root-vol"
  size     = 20
  image_id = data.openstack_images_image_v2.ubuntu.id
}

module "data_volumes" {
  source = "../../modules/volume"

  for_each = toset(["ctlplane01", "ctlplane02", "ctlplane03"])
  name     = "${var.environment}-${each.value}-data-vol"
  size     = 60
}

module "ctlplane_nodes" {
  source = "../../modules/instance"

  for_each = toset(["ctlplane01", "ctlplane02", "ctlplane03"])
  name = "${var.environment}-${each.value}"
  flavor_name = var.flavor_name
  key_pair = var.key_pair
  
  port_id = module.ctlplane_ports[each.value].id
  boot_volume_id = module.boot_volumes[each.value].id
  data_volume_id = module.data_volumes[each.value].id
}

module "worker_nodes" {
  source = "../../modules/instance"
  
  for_each = toset(["worker01", "worker02"])
  name = "${var.environment}-${each.value}"
  flavor_name = var.worker_flavor_name
  key_pair = var.key_pair

  port_id = module.worker_ports[each.value].id
  boot_volume_id = module.boot_volumes[each.value].id
}

data "openstack_networking_network_v2" "fip_net_name" {
  network_id = var.external_network_id
}

resource "openstack_networking_floatingip_v2" "fip" {
  pool = data.openstack_networking_network_v2.fip_net_name.name
}

resource "openstack_networking_floatingip_associate_v2" "fip_attach" {
  floating_ip = openstack_networking_floatingip_v2.fip.address
  port_id = module.ctlplane_ports["ctlplane01"].id
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../../ansible/inventory/inventory.yaml"

  content = templatefile("${path.module}/templates/inventory.yaml.tftpl", {
    environment = var.environment 
    control_plane_ips = {
      for name, port in module.ctlplane_ports :
      name => port.fixed_ips[0]
    }
    worker_node_ips = {
      for name, port in module.worker_ports :
      name => port.fixed_ips[0]
    }
  })
}

resource "terraform_data" "copy_files" {
  triggers_replace = [ local_file.ansible_inventory.content_sha256 ]
  
  depends_on = [ openstack_networking_floatingip_associate_v2.fip_attach ]

  connection {
    type = "ssh"
    host = openstack_networking_floatingip_v2.fip.address
    user = "ubuntu"
    private_key = file("/home/ubuntu/rpc_keypair")
    timeout = "5m"
  }

  provisioner "file" {
    source = local_file.ansible_inventory.filename
  
    destination = "/home/ubuntu/inventory.yaml"
 }
}
  
