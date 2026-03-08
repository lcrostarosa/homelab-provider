terraform {
  required_providers {
    uptimekuma = {
      source  = "breml/uptimekuma"
      version = "~> 0.1"
    }
  }
}

provider "uptimekuma" {
  url      = var.uptime_kuma_url
  username = var.uptime_kuma_username
  password = var.uptime_kuma_password
}

variable "uptime_kuma_url" {
  type = string
}

variable "uptime_kuma_username" {
  type = string
}

variable "uptime_kuma_password" {
  type      = string
  sensitive = true
}

variable "telegram_bot_token" {
  type      = string
  sensitive = true
}

variable "telegram_chat_id" {
  type = string
}

module "monitoring" {
  source = "github.com/lcrostarosa/homelab-provider//modules/monitoring?ref=v1.0.0"

  services = {
    myapp = {
      monitor = {
        name  = "My App"
        url   = "http://myapp:8080"
        group = "core"
        tags  = ["critical"]
      }
    }
  }

  telegram_bot_token          = var.telegram_bot_token
  telegram_chat_id            = var.telegram_chat_id
  n8n_uptime_kuma_webhook_url = "http://n8n:5678/webhook/uptime-kuma"
}

output "summary" {
  value = module.monitoring.monitor_summary
}
