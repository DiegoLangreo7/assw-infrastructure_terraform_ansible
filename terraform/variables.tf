variable "red_proyecto" {
  description = "Nombre de la red interna de OpenStack donde se desplegara la infraestructura"
  type        = string
  default     = "" 
}

variable "subred_cidr" {
  description = "Rango de direcciones IP de la red interna (para permitir SSH)"
  type        = string
  default     = ""
}

variable "fip_publica" {
  description = "Direccion IP flotante externa asignada para el acceso al balanceador"
  type        = string
  default     = "" 
}

variable "flavor_base" {
  description = "Tamaño de las maquinas del proyecto"
  type        = string
  default     = "ephym_mini_1" 
}

variable "imagen_base" {
  description = "Sistema operativo de las maquinas base"
  type        = string
  default     = "Ubuntu-26.04"
}