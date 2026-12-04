provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  insecure  = var.proxmox_insecure
}

locals {
  vm_ip = {
    for name, vm in var.vms : name => split("/", vm.ip_cidr)[0]
  }

  vm_names = {
    for name, vm in var.vms : name => "k8s-${name}-${var.student_user}"
  }
}

resource "proxmox_virtual_environment_vm" "k8s" {
  for_each = var.vms

  name      = local.vm_names[each.key]
  vm_id     = each.value.vm_id
  node_name = var.proxmox_node_name
  started   = true

  clone {
    vm_id = var.template_vm_id
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = var.datastore_id
    interface    = "scsi0"
    size         = each.value.disk_gb
  }

  network_device {
    bridge = var.bridge
    model  = "virtio"
  }

  initialization {
    datastore_id = var.datastore_id

    ip_config {
      ipv4 {
        address = each.value.ip_cidr
        gateway = var.network_gateway
      }
    }

    user_account {
      username = var.vm_user
      password = var.vm_password
      keys     = [trimspace(file(pathexpand(var.ssh_public_key_path)))]
    }
  }
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content = templatefile("${path.module}/inventory.ini.tftpl", {
    vm_user              = var.vm_user
    ssh_private_key_path = pathexpand(var.ssh_private_key_path)
    student_user         = var.student_user
    master_ip            = local.vm_ip["master"]
    worker1_ip           = local.vm_ip["worker1"]
    worker2_ip           = local.vm_ip["worker2"]
  })

  depends_on = [proxmox_virtual_environment_vm.k8s]
}
