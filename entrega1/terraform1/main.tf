
terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.112"
    }
  }
}

# Conexion con Proxmox 9.2
provider "proxmox" {
  endpoint  = "https://172.16.90.200:8006/"
  api_token = var.proxmox_api_token
  insecure  = true
}

# Token guardado en terraform.tfvars
variable "proxmox_api_token" {
  type      = string
  sensitive = true
}

# Definicion de las tres maquinas del ejercicio
locals {
  vms = {
    BBDDjoaquin = {
      vm_id    = 101
      hostname = "servidorBBDDjoaquin"
      ip       = "172.16.90.151/24"
      package  = "python3-pip"
      service  = ""
      upgrade  = false
    }

    WEB2joaquin = {
      vm_id    = 102
      hostname = "servidorWebjoaquin"
      ip       = "172.16.90.152/24"
      package  = "nginx"
      service  = "nginx"
      upgrade  = false
    }

    WEB3joaquin = {
      vm_id    = 103
      hostname = "servidorWeb2joaquin"
      ip       = "172.16.90.153/24"
      package  = "apache2"
      service  = "apache2"
      upgrade  = true
    }
  }
}

# Crear las tres maquinas a partir de la plantilla 500
resource "proxmox_virtual_environment_vm" "servidores" {
  for_each = local.vms

  name      = each.key
  vm_id     = each.value.vm_id
  node_name = "pve"

  clone {
    vm_id = 500
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 1024
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  # Configurar Ubuntu con Cloud-init
  initialization {
    datastore_id = "local-lvm"

    ip_config {
      ipv4 {
        address = each.value.ip
        gateway = "172.16.90.2"
      }
    }

    user_account {
      username = "ubuntu"

      keys = [
        trimspace(file(pathexpand("~/.ssh/id_rsa.pub")))
      ]
    }
  }

  started = true

  # Configuracion e instalacion automatica de software
  provisioner "remote-exec" {
    inline = concat(
      [
        "cloud-init status --wait",
        "echo 'preserve_hostname: true' | sudo tee /etc/cloud/cloud.cfg.d/99-preserve-hostname.cfg",
        "sudo hostnamectl set-hostname ${each.value.hostname}",
        "sudo apt-get update"
      ],

      # Solo WEB3 actualiza todos los paquetes
      each.value.upgrade ? [
        "sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y"
      ] : [],

      # Instalar el paquete correspondiente
      [
        "sudo DEBIAN_FRONTEND=noninteractive apt-get install -y ${each.value.package}"
      ],

      # Iniciar y habilitar el servicio, cuando exista
      each.value.service != "" ? [
        "sudo systemctl enable --now ${each.value.service}"
      ] : []
    )

    connection {
      type        = "ssh"
      user        = "ubuntu"
      host        = split("/", each.value.ip)[0]
      private_key = file(pathexpand("~/.ssh/id_rsa"))
      timeout     = "15m"
    }
  }
}

# Mostrar las IP y hostnames al finalizar
output "maquinas" {
  value = {
    for nombre, vm in local.vms :
    nombre => {
      ip       = split("/", vm.ip)[0]
      hostname = vm.hostname
    }
  }
}
