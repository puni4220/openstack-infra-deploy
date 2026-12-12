resource "openstack_blockstorage_volume_v3" "this" {
  name = var.name
  size = var.size
  image_id = var.image_id
  volume_type = var.volume_type
  availability_zone = var.availability_zone
}
