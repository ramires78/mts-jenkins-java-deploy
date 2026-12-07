# получаю внутренний ip сборочной виртуалки
output "build_ip" {
  value = mws_compute_virtual_machine.build.status.network.network_interfaces[0].addresses[0].ip_address
}

# получаю внутренний ip виртуалки с приложением
output "stage_ip" {
  value = mws_compute_virtual_machine.stage.status.network.network_interfaces[0].addresses[0].ip_address
}
