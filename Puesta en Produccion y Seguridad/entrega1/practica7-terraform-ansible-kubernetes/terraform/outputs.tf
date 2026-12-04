output "maquinas" {
  description = "Máquinas creadas para el cluster Kubernetes"
  value = {
    for name, vm in var.vms : name => {
      vm_name = local.vm_names[name]
      vm_id   = vm.vm_id
      ip      = split("/", vm.ip_cidr)[0]
      role    = vm.role
    }
  }
}

output "siguiente_paso" {
  value = "Cuando terraform termine, ejecuta: cd ../ansible && ansible-playbook -i inventory.ini site.yml"
}
