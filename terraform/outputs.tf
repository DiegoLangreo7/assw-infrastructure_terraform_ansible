resource "local_file" "ansible_inventory" {
  filename = "../ansible/inventory.ini"
  content  = <<-EOF
[lb_front]
%{ for ip in openstack_compute_instance_v2.fw_publico[*].network.0.fixed_ip_v4 ~}
${ip}
%{ endfor ~}

[lb_back]
%{ for ip in openstack_compute_instance_v2.fw_privado[*].network.0.fixed_ip_v4 ~}
${ip}
%{ endfor ~}

[lb_bbdd]
%{ for ip in openstack_compute_instance_v2.fw_intranet[*].network.0.fixed_ip_v4 ~}
${ip}
%{ endfor ~}

[frontends]
%{ for ip in openstack_compute_instance_v2.front[*].network.0.fixed_ip_v4 ~}
${ip}
%{ endfor ~}

[backends]
%{ for ip in openstack_compute_instance_v2.back[*].network.0.fixed_ip_v4 ~}
${ip}
%{ endfor ~}

[database]
%{ for ip in openstack_compute_instance_v2.sgbd[*].network.0.fixed_ip_v4 ~}
${ip}
%{ endfor ~}

[all:vars]
ansible_user=assw2026
ansible_ssh_private_key_file=proyecto_key.pem
ansible_become=yes
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
repo_front=https://github.com/DavidCG-27/assw-frontend.git
repo_back=https://github.com/DavidCG-27/assw-backend.git
repo_bbdd=https://github.com/DavidCG-27/assw-bbdd.git
  EOF
}

output "ip_publica_acceso" {
  description = "IP publica de acceso a la infraestructura"
  value       = var.fip_publica
}