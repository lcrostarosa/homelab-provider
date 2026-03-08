locals {
  http_services = {
    for k, v in var.services : k => v.monitor
    if try(v.monitor, null) != null
  }

  extra_monitors    = var.extra_monitors
  all_http_monitors = merge(local.http_services, local.extra_monitors)

  service_groups = distinct([for k, v in local.http_services : v.group])
  extra_groups   = distinct([for k, v in local.extra_monitors : v.group])
  tcp_groups     = distinct([for k, v in var.tcp_monitors : v.group])
  all_groups     = distinct(concat(local.service_groups, local.extra_groups, local.tcp_groups))

  group_names     = var.group_names
  tag_definitions = var.tag_definitions
  monitor_defaults = var.monitor_defaults

  service_tags = flatten([for k, v in local.http_services : try(v.tags, [])])
  extra_tags   = flatten([for k, v in local.extra_monitors : try(v.tags, [])])
  tcp_tags     = flatten([for k, v in var.tcp_monitors : try(v.tags, [])])
  all_tags     = toset(concat(local.service_tags, local.extra_tags, local.tcp_tags))
}

resource "uptimekuma_notification_telegram" "telegram" {
  name       = "Telegram Alerts"
  bot_token  = var.telegram_bot_token
  chat_id    = var.telegram_chat_id
  is_active  = true
  is_default = true
}

resource "uptimekuma_notification_webhook" "n8n" {
  name                 = "n8n-uptime-kuma"
  webhook_url          = var.n8n_uptime_kuma_webhook_url
  webhook_content_type = "json"
  is_active            = true
  is_default           = true
}

resource "uptimekuma_tag" "tags" {
  for_each = { for k, v in local.tag_definitions : k => v if contains(local.all_tags, k) }

  name  = each.key
  color = each.value.color
}

resource "uptimekuma_monitor_group" "groups" {
  for_each = toset(local.all_groups)

  name             = try(local.group_names[each.key], each.key)
  active           = true
  notification_ids = [uptimekuma_notification_telegram.telegram.id, uptimekuma_notification_webhook.n8n.id]
}

resource "uptimekuma_monitor_http" "services" {
  for_each = local.all_http_monitors

  name                  = each.value.name
  url                   = each.value.url
  interval              = local.monitor_defaults.interval
  timeout               = local.monitor_defaults.timeout
  max_retries           = local.monitor_defaults.max_retries
  retry_interval        = local.monitor_defaults.retry_interval
  resend_interval       = local.monitor_defaults.resend_interval
  accepted_status_codes = try(each.value.accepted_status_codes, ["200-399"])
  active                = true
  parent                = uptimekuma_monitor_group.groups[each.value.group].id
  notification_ids      = [uptimekuma_notification_telegram.telegram.id, uptimekuma_notification_webhook.n8n.id]

  tags = [
    for t in try(each.value.tags, []) : {
      tag_id = uptimekuma_tag.tags[t].id
    }
  ]
}

resource "uptimekuma_monitor_tcp_port" "tcp" {
  for_each = var.tcp_monitors

  name             = each.value.name
  hostname         = each.value.host
  port             = each.value.port
  interval         = local.monitor_defaults.interval
  max_retries      = local.monitor_defaults.max_retries
  retry_interval   = local.monitor_defaults.retry_interval
  resend_interval  = local.monitor_defaults.resend_interval
  active           = true
  parent           = uptimekuma_monitor_group.groups[each.value.group].id
  notification_ids = [uptimekuma_notification_telegram.telegram.id, uptimekuma_notification_webhook.n8n.id]

  tags = [
    for t in try(each.value.tags, []) : {
      tag_id = uptimekuma_tag.tags[t].id
    }
  ]
}
