# homelab-provider

Reusable Terraform modules for homelab infrastructure.

## Modules

### `dns-record`

Creates a Cloudflare CNAME record pointing a subdomain to a Cloudflare Tunnel. Optionally gates access behind Cloudflare Zero Trust (WARP device posture).

**Usage:**

```hcl
module "dns" {
  source = "github.com/lcrostarosa/homelab-provider//modules/dns-record?ref=v1.0.0"

  subdomain          = "myapp"
  cloudflare_zone_id = var.cloudflare_zone_id
  tunnel_id          = var.tunnel_id
}
```

**With Zero Trust gating:**

```hcl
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
```

**Inputs:**

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `subdomain` | Service subdomain (e.g. `adguard`, `grafana`) | `string` | — | yes |
| `cloudflare_zone_id` | Cloudflare Zone ID | `string` | — | yes |
| `tunnel_id` | Cloudflare Tunnel ID | `string` | — | yes |
| `internal` | Gate behind Cloudflare Access (WARP posture) | `bool` | `false` | no |
| `domain` | Base domain (e.g. `example.com`). Required when `internal = true` | `string` | `""` | no |
| `cloudflare_account_id` | Cloudflare Account ID. Required when `internal = true` | `string` | `""` | no |
| `warp_posture_rule_id` | WARP device posture rule ID. Required when `internal = true` | `string` | `""` | no |
| `local_domain` | Local DNS hostname. Optional | `string` | `""` | no |
| `docker_host_ip` | LAN IP of Docker host. Optional | `string` | `""` | no |

**Outputs:**

| Name | Description |
|------|-------------|
| `record_id` | Cloudflare DNS record ID |
| `hostname` | Full hostname (FQDN) |

---

### `monitoring`

Manages Uptime Kuma monitors, tags, groups, and notifications. Supports HTTP and TCP monitors with Telegram and webhook notifications.

**Usage:**

```hcl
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
```

**Inputs:**

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `services` | Services map — entries with a `monitor` block get an HTTP monitor | `any` | — | yes |
| `extra_monitors` | Extra HTTP monitors not tied to a service | `any` | `{}` | no |
| `tcp_monitors` | TCP port monitors | `any` | `{}` | no |
| `telegram_bot_token` | Telegram bot token for alerts | `string` | — | yes |
| `telegram_chat_id` | Telegram chat ID for alerts | `string` | — | yes |
| `n8n_uptime_kuma_webhook_url` | n8n webhook URL for status change notifications | `string` | `""` | yes |
| `group_names` | Map of group keys to display names | `map(string)` | *(see defaults)* | no |
| `tag_definitions` | Map of tag keys to `{ color }` objects | `map(object)` | *(see defaults)* | no |
| `monitor_defaults` | Default monitor timing settings | `object` | *(see defaults)* | no |

**Outputs:**

| Name | Description |
|------|-------------|
| `monitor_groups` | Uptime Kuma monitor group IDs |
| `http_monitor_count` | Number of HTTP monitors |
| `tcp_monitor_count` | Number of TCP monitors |
| `monitor_summary` | Summary of all monitors |

## License

MIT
