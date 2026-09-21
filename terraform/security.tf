# --- REGLA BASE: Administración SSH ---
resource "openstack_networking_secgroup_v2" "sg_ssh_interno" {
  name        = "sg-proyecto-ssh-interno"
  description = "Permite acceso SSH desde el nodo de control a todas las maquinas"
}

resource "openstack_networking_secgroup_rule_v2" "ssh_interno_rule" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.subred_cidr
  security_group_id = openstack_networking_secgroup_v2.sg_ssh_interno.id
}

# --- CAPA 1: LB Front (DMZ Pública) ---
resource "openstack_networking_secgroup_v2" "sg_lb_front" { 
  name = "sg-proyecto-lb-front" 
}

resource "openstack_networking_secgroup_rule_v2" "lb_front_http" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.sg_lb_front.id
}

# --- CAPA 2: Frontends ---
resource "openstack_networking_secgroup_v2" "sg_frontends" { 
  name = "sg-proyecto-frontends" 
}

resource "openstack_networking_secgroup_rule_v2" "frontends_from_lb" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_group_id   = openstack_networking_secgroup_v2.sg_lb_front.id
  security_group_id = openstack_networking_secgroup_v2.sg_frontends.id
}

# --- CAPA 3: LB Back (DMZ Privada) ---
resource "openstack_networking_secgroup_v2" "sg_lb_back" { 
  name = "sg-proyecto-lb-back" 
}

resource "openstack_networking_secgroup_rule_v2" "lb_back_from_front" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 8080
  port_range_max    = 8080
  remote_group_id   = openstack_networking_secgroup_v2.sg_frontends.id
  security_group_id = openstack_networking_secgroup_v2.sg_lb_back.id
}

# --- CAPA 4: Backends ---
resource "openstack_networking_secgroup_v2" "sg_backends" { 
  name = "sg-proyecto-backends" 
}

resource "openstack_networking_secgroup_rule_v2" "backends_from_lb" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 8080
  port_range_max    = 8080
  remote_group_id   = openstack_networking_secgroup_v2.sg_lb_back.id
  security_group_id = openstack_networking_secgroup_v2.sg_backends.id
}

# --- CAPA 5: LB BBDD (Intranet) ---
resource "openstack_networking_secgroup_v2" "sg_lb_bbdd" { 
  name = "sg-proyecto-lb-bbdd" 
}

resource "openstack_networking_secgroup_rule_v2" "lb_bbdd_from_back" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 5000
  port_range_max    = 5000
  remote_group_id   = openstack_networking_secgroup_v2.sg_backends.id
  security_group_id = openstack_networking_secgroup_v2.sg_lb_bbdd.id
}

# --- CAPA 6: Database ---
resource "openstack_networking_secgroup_v2" "sg_database" { 
  name = "sg-proyecto-database" 
}

resource "openstack_networking_secgroup_rule_v2" "database_from_lb" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 5000
  port_range_max    = 5000
  remote_group_id   = openstack_networking_secgroup_v2.sg_lb_bbdd.id
  security_group_id = openstack_networking_secgroup_v2.sg_database.id
}