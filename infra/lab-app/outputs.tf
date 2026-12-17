output "waf_public_ip" {
  value       = azurerm_public_ip.agw.ip_address
  description = "Point d'entrée unique : http://<cette IP>"
}

output "juice_private_ip" {
  value = azurerm_container_group.juice.ip_address
}
