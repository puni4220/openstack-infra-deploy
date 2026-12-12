resource "openstack_networking_secgroup_v2" "this" {
  name = "${var.name}-secgroup"
  description = "Allow all traffic"
}

resource "openstack_networking_secgroup_rule_v2" "ipv4_ingress" {
  direction = "ingress"
  ethertype = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.this.id
}

resource "openstack_networking_secgroup_rule_v2" "ipv6_ingress" {
  direction = "ingress"
  ethertype = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.this.id
}
