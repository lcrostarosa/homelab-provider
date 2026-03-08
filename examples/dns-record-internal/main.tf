terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "cloudflare_zone_id" {
  type = string
}

variable "cloudflare_account_id" {
  type = string
}

variable "tunnel_id" {
  type = string
}

variable "warp_posture_rule_id" {
  type = string
}

module "dns" {
  source = "github.com/lcrostarosa/homelab-provider//modules/dns-record?ref=v1.0.0"

  subdomain             = "internal-app"
  cloudflare_zone_id    = var.cloudflare_zone_id
  tunnel_id             = var.tunnel_id
  internal              = true
  domain                = "example.com"
  cloudflare_account_id = var.cloudflare_account_id
  warp_posture_rule_id  = var.warp_posture_rule_id
}

output "hostname" {
  value = module.dns.hostname
}
