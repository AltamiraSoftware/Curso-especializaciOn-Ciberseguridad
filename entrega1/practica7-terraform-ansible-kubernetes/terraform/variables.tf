variable "proxmox_endpoint" {
  description = "URL de la API de Proxmox"
  type        = string
  default     = "https://172.16.90.200:8006/"
}

variable "proxmox_api_token" {
  description = "Token API de Proxmox con formato usuario@realm!token_id=secret"
  type        = string
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Permite certificado TLS autofirmado de Proxmox"
  type        = bool
  default     = true
}

variable "proxmox_node_name" {
  description = "Nodo Proxmox donde se crearán las VMs"
  type        = string
  default     = "pve"
}

variable "template_vm_id" {
  description = "ID de la plantilla cloud-init de Ubuntu/Debian en Proxmox"
  type        = number
  default     = 500
}

variable "datastore_id" {
  description = "Datastore para cloud-init y discos"
  type        = string
  default     = "local-lvm"
}

variable "bridge" {
  description = "Bridge de red de Proxmox"
  type        = string
  default     = "vmbr0"
}

variable "ssh_public_key_path" {
  description = "Ruta de la clave pública SSH autorizada en las VMs"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "ssh_private_key_path" {
  description = "Ruta de la clave privada SSH usada por Ansible"
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "vm_user" {
  description = "Usuario cloud-init creado en las VMs"
  type        = string
  default     = "ubuntu"
}

variable "vm_password" {
  description = "Contraseña temporal del usuario cloud-init para entrar por consola Proxmox"
  type        = string
  sensitive   = true
  default     = "ubuntu"
}

variable "student_user" {
  description = "Nombre/apellido/usuario del alumno para nombrar recursos y mostrar en la web"
  type        = string
  default     = "joaquin"
}

variable "network_gateway" {
  description = "Gateway IPv4 de las VMs"
  type        = string
  default     = "172.16.90.200"
}

variable "vms" {
  description = "Definición de las 3 máquinas del cluster"
  type = map(object({
    vm_id   = number
    ip_cidr = string
    role    = string
    cores   = number
    memory  = number
    disk_gb = number
  }))
  default = {
    master = {
      vm_id   = 201
      ip_cidr = "172.16.90.161/24"
      role    = "control_plane"
      cores   = 2
      memory  = 2048
      disk_gb = 20
    }
    worker1 = {
      vm_id   = 202
      ip_cidr = "172.16.90.162/24"
      role    = "worker"
      cores   = 2
      memory  = 2048
      disk_gb = 20
    }
    worker2 = {
      vm_id   = 203
      ip_cidr = "172.16.90.163/24"
      role    = "worker"
      cores   = 2
      memory  = 2048
      disk_gb = 20
    }
  }
}
