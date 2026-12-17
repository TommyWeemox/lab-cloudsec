# -----------------------------------------------------------------------------
# waf.tf : Application Gateway WAF v2 devant Juice Shop
# -----------------------------------------------------------------------------
# Environ 0,40 EUR par heure avec une instance : détruire en fin de séance.

resource "azurerm_public_ip" "agw" {
  name                = "pip-agw-lab-waf"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

resource "azurerm_web_application_firewall_policy" "lab" {
  name                = "wafpol-lab"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  tags                = local.tags

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    max_request_body_size_in_kb = 128
    file_upload_limit_in_mb     = 100
  }

  managed_rules {
    managed_rule_set {
      type    = "Microsoft_DefaultRuleSet"
      version = "2.1"
    }
    managed_rule_set {
      type    = "Microsoft_BotManagerRuleSet"
      version = "1.1"
    }
  }
}

resource "azurerm_application_gateway" "waf" {
  name                              = "agw-lab-waf"
  location                          = azurerm_resource_group.app.location
  resource_group_name               = azurerm_resource_group.app.name
  firewall_policy_id                = azurerm_web_application_firewall_policy.lab.id
  force_firewall_policy_association = true
  tags                              = local.tags

  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 1
  }

  ssl_policy {
    policy_type = "Predefined"
    policy_name = "AppGwSslPolicy20220101"
  }

  gateway_ip_configuration {
    name      = "gwip"
    subnet_id = azurerm_subnet.appgw.id
  }

  frontend_ip_configuration {
    name                 = "feip-public"
    public_ip_address_id = azurerm_public_ip.agw.id
  }

  frontend_port {
    name = "port-80"
    port = 80
  }

  backend_address_pool {
    name         = "pool-juice"
    ip_addresses = [azurerm_container_group.juice.ip_address]
  }

  backend_http_settings {
    name                  = "bs-juice-3000"
    protocol              = "Http"
    port                  = local.juice_port
    cookie_based_affinity = "Disabled"
    request_timeout       = 20
  }

  http_listener {
    name                           = "lst-http-80"
    frontend_ip_configuration_name = "feip-public"
    frontend_port_name             = "port-80"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "rule-juice"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "lst-http-80"
    backend_address_pool_name  = "pool-juice"
    backend_http_settings_name = "bs-juice-3000"
  }
}

# Logs vers Log Analytics, en tables dédiées (AGWAccessLogs, AGWFirewallLogs...)
resource "azurerm_monitor_diagnostic_setting" "agw" {
  name                           = "diag-agw-waf"
  target_resource_id             = azurerm_application_gateway.waf.id
  log_analytics_workspace_id     = data.azurerm_log_analytics_workspace.platform.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }
  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }
  enabled_log {
    category = "ApplicationGatewayPerformanceLog"
  }
}
