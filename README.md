```text
+--------------------------------------------------------------+
|                                                              |
|        +-----+      ___ _   _ _____ ____      _              |
|       /     /|     |_ _| \ | |  ___|  _ \    / \             |
|      +-----+ |      | ||  \| | |_  | |_) |  / _ \            |
|      | IaC | +      | || |\  |  _| |  _ <  / ___ \           |
|      +-----+/      |___|_| \_|_|   |_| \_\/_/   \_\          |
|                                                              |
|   > Despliegue automatizado en OpenStack (Terraform/Ansible) |
|                                                              |
+--------------------------------------------------------------+
```

---

## Qué es

Infraestructura como código (**IaC**) para desplegar y configurar automáticamente una arquitectura web segura de **6 capas (8 instancias)** en **OpenStack**, segmentada mediante grupos de seguridad y firewalls en cascada (DMZ pública, DMZ privada e intranet).

- **Aprovisionamiento (Terraform):** crea las 8 instancias Ubuntu, 6 grupos de seguridad encadenados, IP flotante, clave SSH RSA efímera (`cloud-init`) e inventario dinámico de Ansible.
- **Configuración (Ansible):** endurece todas las máquinas con **UFW** y **Fail2Ban**, despliega balanceadores **Nginx** (con ModSecurity en el perímetro) y levanta las capas Frontend, Backend y Base de Datos como servicios `systemd`.

![Arquitectura del sistema](docs/arquitectura.png)

```text
assw-infrastructure_terraform_ansible/
|-- docs/
|   +-- arquitectura.png          # Diagrama conceptual de la arquitectura
|-- terraform/
|   |-- providers.tf              # Providers OpenStack, TLS y Local
|   |-- variables.tf              # Variables de red, flavor e imagen
|   |-- terraform.tfvars.example  # Plantilla de configuracion del entorno
|   |-- security.tf               # 6 Security Groups encadenados + SSH
|   |-- main.tf                   # 8 instancias, FIP y clave RSA 4096
|   |-- cloud-init.yaml           # Inyeccion de usuario y clave SSH
|   +-- outputs.tf                # Generacion de ansible/inventory.ini
+-- ansible/
    |-- site.yml                  # Playbook maestro
    +-- playbooks/
        |-- common.yml            # UFW + Fail2Ban (SSH)
        |-- database.yml          # Servicio API de BBDD (systemd)
        |-- backend.yml           # Servicios API Backend (systemd)
        |-- frontend.yml          # Nginx + SSI
        +-- loadbalancers.yml     # Nginx reverse proxy + ModSecurity
```

---

## Tecnologías

![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=flat-square&logo=terraform&logoColor=white)
![Ansible](https://img.shields.io/badge/Ansible-Automation-EE0000?style=flat-square&logo=ansible&logoColor=white)
![OpenStack](https://img.shields.io/badge/OpenStack-Cloud-ED1944?style=flat-square&logo=openstack&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-Load%20Balancer-009639?style=flat-square&logo=nginx&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-Cloud--Init-E95420?style=flat-square&logo=ubuntu&logoColor=white)
![Security](https://img.shields.io/badge/Security-UFW%20%7C%20Fail2Ban-555555?style=flat-square)

---

## Cómo probarlo

Requiere **Terraform**, **Ansible** y credenciales de un proyecto en **OpenStack** (`openrc.sh`).

```bash
git clone https://github.com/DiegoLangreo7/assw-infrastructure_terraform_ansible.git
cd assw-infrastructure_terraform_ansible

# 1. Cargar credenciales de OpenStack
source ruta/a/tu/openrc.sh

# 2. Configurar variables del entorno y aprovisionar infraestructura
cd terraform
cp terraform.tfvars.example terraform.tfvars   # Editar con tu red, CIDR y FIP
terraform init
terraform apply

# 3. Esperar 1-2 minutos a que cloud-init finalice y ejecutar Ansible
cd ../ansible
ansible-playbook -i inventory.ini site.yml
```

Al terminar, accede a `http://<tu-ip-flotante>` en el navegador y recarga la página para comprobar el balanceo de carga entre los nodos frontend.

---

## Autores

- **Diego García González** ([@DiegoLangreo7](https://github.com/DiegoLangreo7))
- **David Covián** ([@DavidCG-27](https://github.com/DavidCG-27))
