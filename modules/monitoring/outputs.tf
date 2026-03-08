output "monitor_groups" {
  description = "Uptime Kuma monitor group IDs"
  value = {
    for k, v in uptimekuma_monitor_group.groups : k => v.id
  }
}

output "http_monitor_count" {
  description = "Number of HTTP monitors"
  value       = length(uptimekuma_monitor_http.services)
}

output "tcp_monitor_count" {
  description = "Number of TCP monitors"
  value       = length(uptimekuma_monitor_tcp_port.tcp)
}

output "monitor_summary" {
  description = "Summary of all monitors"
  value = {
    http_monitors = length(uptimekuma_monitor_http.services)
    tcp_monitors  = length(uptimekuma_monitor_tcp_port.tcp)
    groups        = length(uptimekuma_monitor_group.groups)
  }
}
