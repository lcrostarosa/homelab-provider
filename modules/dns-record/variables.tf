variable "subdomain" {
  description = "Service subdomain (e.g. adguard, grafana)"
  type        = string
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}

variable "tunnel_id" {
  description = "Cloudflare Tunnel ID"
  type        = string
}

variable "internal" {
  description = "If true, gate behind Cloudflare Access (WARP posture) and create AdGuard DNS rewrites"
  type        = bool
  default     = false
}

variable "local_domain" {
  description = "Local DNS hostname (e.g. sonarr.local). Required when internal = true."
  type        = string
  default     = ""
}

variable "docker_host_ip" {
  description = "LAN IP of Docker host for AdGuard DNS rewrites. Required when internal = true."
  type        = string
  default     = ""
}

variable "domain" {
  description = "Base domain for split DNS rewrite (e.g. crostamusic.com). Required when internal = true."
  type        = string
  default     = ""
}

variable "cloudflare_account_id" {
  description = "Cloudflare Account ID. Required when internal = true."
  type        = string
  default     = ""
}

variable "warp_posture_rule_id" {
  description = "ID of the account-level WARP device posture rule. Required when internal = true."
  type        = string
  default     = ""
}
