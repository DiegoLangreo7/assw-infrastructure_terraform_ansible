# --- Recogemos valores de openstack ---
data "openstack_images_image_v2" "ubuntu" { 
  name = var.imagen_base 
}
data "openstack_compute_flavor_v2" "flavor" { 
  name = var.flavor_base 
}
data "openstack_networking_network_v2" "red" { 
  name = var.red_proyecto 
}

# --- GENERACIÓN DE CLAVES SSH ---
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}
resource "local_file" "private_key" {
  content         = tls_private_key.ssh_key.private_key_pem
  filename        = "${path.module}/../ansible/proyecto_key.pem"
  file_permission = "0600"
}

# --- INYECCIÓN EN CLOUD-INIT ---
locals {
  cloud_init_cargado = templatefile("${path.module}/cloud-init.yaml", {
    username       = "assw2026"
    ssh_public_key = tls_private_key.ssh_key.public_key_openssh
  })
}

# --- IP Flotante
data "openstack_networking_port_v2" "puerto_fw_publico" {
  device_id  = openstack_compute_instance_v2.fw_publico[0].id
  network_id = data.openstack_networking_network_v2.red.id
}
resource "openstack_networking_floatingip_associate_v2" "fip_assoc" {
  floating_ip = var.fip_publica
  port_id     = data.openstack_networking_port_v2.puerto_fw_publico.id
}

# 1. FW1 / LB1: Perimetral Público
resource "openstack_compute_instance_v2" "fw_publico" {
  count           = 1
  name            = "miw-fw-publico-01"
  flavor_id       = data.openstack_compute_flavor_v2.flavor.id
  image_id        = data.openstack_images_image_v2.ubuntu.id
  security_groups = [openstack_networking_secgroup_v2.sg_lb_front.name, openstack_networking_secgroup_v2.sg_ssh_interno.name]
  network { uuid = data.openstack_networking_network_v2.red.id }
  user_data = local.cloud_init_cargado
}

# 2. CAPA FRONTEND
resource "openstack_compute_instance_v2" "front" {
  count           = 2
  name            = "miw-front-0${count.index + 1}"
  flavor_id       = data.openstack_compute_flavor_v2.flavor.id
  image_id        = data.openstack_images_image_v2.ubuntu.id
  security_groups = [openstack_networking_secgroup_v2.sg_frontends.name, openstack_networking_secgroup_v2.sg_ssh_interno.name]
  network { uuid = data.openstack_networking_network_v2.red.id }
  user_data = local.cloud_init_cargado
}

# 3. FW2 / LB2: Intermedio DMZ Privada
resource "openstack_compute_instance_v2" "fw_privado" {
  count           = 1
  name            = "miw-fw-privado-01"
  flavor_id       = data.openstack_compute_flavor_v2.flavor.id
  image_id        = data.openstack_images_image_v2.ubuntu.id
  security_groups = [openstack_networking_secgroup_v2.sg_lb_back.name, openstack_networking_secgroup_v2.sg_ssh_interno.name]
  network { uuid = data.openstack_networking_network_v2.red.id }
  user_data = local.cloud_init_cargado
}

# 4. CAPA BACKEND
resource "openstack_compute_instance_v2" "back" {
  count           = 2
  name            = "miw-back-0${count.index + 1}"
  flavor_id       = data.openstack_compute_flavor_v2.flavor.id
  image_id        = data.openstack_images_image_v2.ubuntu.id
  security_groups = [openstack_networking_secgroup_v2.sg_backends.name, openstack_networking_secgroup_v2.sg_ssh_interno.name]
  network { uuid = data.openstack_networking_network_v2.red.id }
  user_data = local.cloud_init_cargado
}

# 5. FW3: Intermedio Intranet
resource "openstack_compute_instance_v2" "fw_intranet" {
  count           = 1
  name            = "miw-fw-intranet-01"
  flavor_id       = data.openstack_compute_flavor_v2.flavor.id
  image_id        = data.openstack_images_image_v2.ubuntu.id
  security_groups = [openstack_networking_secgroup_v2.sg_lb_bbdd.name, openstack_networking_secgroup_v2.sg_ssh_interno.name]
  network { uuid = data.openstack_networking_network_v2.red.id }
  user_data = local.cloud_init_cargado
}

# 6. CAPA SGBD
resource "openstack_compute_instance_v2" "sgbd" {
  count           = 1
  name            = "miw-sgbd-01"
  flavor_id       = data.openstack_compute_flavor_v2.flavor.id
  image_id        = data.openstack_images_image_v2.ubuntu.id
  security_groups = [openstack_networking_secgroup_v2.sg_database.name, openstack_networking_secgroup_v2.sg_ssh_interno.name]
  network { uuid = data.openstack_networking_network_v2.red.id }
  user_data = local.cloud_init_cargado
}