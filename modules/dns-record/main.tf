resource "cloudflare_record" "this" {
  zone_id = var.cloudflare_zone_id
  name    = var.subdomain
  type    = "CNAME"
  content = "${var.tunnel_id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
  comment = "Managed by Terraform - ${var.subdomain} service"
}

resource "cloudflare_zero_trust_access_application" "this" {
  count = var.internal ? 1 : 0

  zone_id                     = var.cloudflare_zone_id
  name                        = "${var.subdomain} (internal)"
  domain                      = "${var.subdomain}.${var.domain}"
  type                        = "self_hosted"
  session_duration            = "24h"
  allow_authenticate_via_warp = true
}

resource "cloudflare_zero_trust_access_policy" "warp_only" {
  count = var.internal ? 1 : 0

  zone_id        = var.cloudflare_zone_id
  application_id = cloudflare_zero_trust_access_application.this[0].id
  name           = "Require WARP"
  precedence     = 1
  decision       = "allow"

  include {
    device_posture = [var.warp_posture_rule_id]
  }
}
