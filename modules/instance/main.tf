resource "openstack_compute_instance_v2" "instance" {
  name = var.name
  flavor_name = var.flavor_name
  key_pair = var.key_pair
  availability_zone = var.availability_zone

  network {
    port = var.port_id
  }

  block_device {
    uuid = var.boot_volume_id
    source_type = "volume"
    destination_type = "volume"
    boot_index = 0
    delete_on_termination = false
  }
}

resource "openstack_compute_volume_attach_v2" "data_vol" {
  count = var.data_volume_id != null ? 1 : 0

  instance_id = openstack_compute_instance_v2.instance.id
  volume_id = var.data_volume_id
}
