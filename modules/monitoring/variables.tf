variable "services" {
  description = "Services map — entries with a `monitor` block get an HTTP monitor"
  type        = any
}

variable "extra_monitors" {
  description = "Extra HTTP monitors not tied to a service"
  type        = any
  default     = {}
}

variable "tcp_monitors" {
  description = "TCP port monitors"
  type        = any
  default     = {}
}

variable "telegram_bot_token" {
  description = "Telegram bot token for alerts"
  type        = string
  sensitive   = true
}

variable "telegram_chat_id" {
  description = "Telegram chat ID for alerts"
  type        = string
}

variable "n8n_uptime_kuma_webhook_url" {
  description = "n8n webhook URL for status change notifications"
  type        = string
  default     = ""
}

variable "group_names" {
  description = "Map of group keys to display names"
  type        = map(string)
  default = {
    core                  = "Core Infrastructure"
    home_automation       = "Home Automation"
    media                 = "Media"
    productivity          = "Productivity"
    automation_monitoring = "Automation & Monitoring"
    arr_stack             = "Arr Stack"
  }
}

variable "tag_definitions" {
  description = "Map of tag keys to color definitions"
  type = map(object({
    color = string
  }))
  default = {
    critical       = { color = "#ff0000" }
    media          = { color = "#9b59b6" }
    productivity   = { color = "#3498db" }
    infrastructure = { color = "#2ecc71" }
    automation     = { color = "#f39c12" }
  }
}

variable "monitor_defaults" {
  description = "Default monitor timing settings"
  type = object({
    interval        = number
    timeout         = number
    max_retries     = number
    retry_interval  = number
    resend_interval = number
  })
  default = {
    interval        = 60
    timeout         = 30
    max_retries     = 3
    retry_interval  = 30
    resend_interval = 300
  }
}
