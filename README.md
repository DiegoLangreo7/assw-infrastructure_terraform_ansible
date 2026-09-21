# Proyecto de Infraestructura - Despliegue Automatizado (Terraform + Ansible)

Este proyecto automatiza el despliegue y la configuración de una arquitectura web segura de 6 capas (8 máquinas en total) en OpenStack, diseñada con firewalls en cascada (DMZ Pública, DMZ Privada e Intranet). 

La infraestructura se aprovisiona mediante **Terraform**, el cual genera dinámicamente las claves de acceso SSH y el inventario para que **Ansible** configure los servicios de forma desatendida.

## Estructura del Directorio
* `/terraform`: Contiene la definición de la infraestructura (redes, grupos de seguridad, máquinas y generación de claves).
* `/ansible`: Contiene los playbooks para el aprovisionamiento del software (Nginx, aplicaciones web, bases de datos).

---

## Instrucciones de Despliegue para Evaluación

### 1. Autenticación en OpenStack
Antes de iniciar, es necesario cargar las credenciales de OpenStack en el entorno:
`source ruta/a/tu/archivo-openrc.sh`

### 2. Configuración del Entorno (Terraform)
Para garantizar la portabilidad del proyecto, es necesario indicar la red interna sobre la que se van a desplegar las máquinas.

1. Accede al directorio de Terraform:
   `cd terraform`
2. Edita el fichero `terraform.tfvars` recién creado y ajusta las dos variables con los datos de tu tenant en OpenStack:
   * `red_proyecto`: El nombre exacto de tu red interna.
   * `subred_cidr`: El rango de direcciones IP de esa red (necesario para acotar las reglas de seguridad SSH).

### 3. Ejecución del Despliegue
Inicializa los plugins (OpenStack y TLS) y aplica la configuración:
`terraform init`
`terraform apply`

*(Confirma con `yes` cuando el plan lo solicite).*

**¿Qué ocurre en este paso?**
* Se despliegan las 8 instancias y los 6 Grupos de Seguridad encadenados.
* Se inyecta la configuración base mediante `cloud-init`.
* Terraform genera al vuelo una clave RSA y guarda el fichero `proyecto_key.pem` en el directorio de Ansible.
* Terraform escupe el fichero dinámico `inventory.ini` en la carpeta de Ansible, mapeando todas las IPs y asignando las variables de los repositorios.

### 4. Aprovisionamiento del Software (Ansible)
Una vez que Terraform finalice (y tras esperar un par de minutos para que los procesos de `cloud-init` terminen de levantar el usuario y las claves SSH en las instancias creadas), lanza la configuración automatizada:

1. Retrocede y accede al directorio de Ansible:
   `cd ../ansible`
2. Ejecuta el playbook principal (asumiendo que se llama `site.yml` o similar):
   `ansible-playbook -i inventory.ini site.yml`

Ansible utilizará el inventario autogenerado y la clave SSH efímera para entrar en cada máquina y desplegar la aplicación completa respetando la topología de red.

### 5. Resultados obtenidos
Una vez que Ansible finalice, abre tu navegador de cabezera y accede a la dirección http://tuIpFlotante. Con ello verás el fruto de este trabajo en funcionamiento. Prueba a refrescar la página y en el footer observar el cambio de ID (justificando el balanceo de carga).