# okta-terraform-module

Reusable Terraform module provisioning an Okta OIDC application scoped to
its own group and sign-on policy — a "one app -> one group -> one policy"
pattern that avoids apps silently inheriting a broad org-wide default
sign-on rule.

## What it creates

- `okta_app_oauth` — the OIDC application (web/native/browser/service)
- `okta_group` — a dedicated group gating access to that app
- `okta_app_group_assignment` — binds the group to the app
- `okta_policy_signon` + `okta_policy_rule_signon` — a sign-on policy
  scoped to that group only, enforcing MFA and (optionally) a Network
  Zone allowlist for zero-trust access

## Why scope policy per app/group instead of org-wide

A single org-wide sign-on policy is easy to misconfigure once (too
permissive) and hard to audit per-application. Scoping the policy to the
app's own group means:

- Removing a user from the group removes both app access *and* the
  policy's reach — no separate cleanup step to forget.
- A stricter MFA/network requirement for one sensitive app doesn't
  require carving exceptions into the shared org policy.
- Access reviews (SOC 2 / OIG entitlement mapping) map 1:1 to a single
  group per app, instead of parsing rule-priority ordering across a
  shared policy.

## Usage

```hcl
module "internal_dashboard_app" {
  source = "github.com/adityaaravind/okta-terraform-module"

  app_label     = "Internal Dashboard"
  app_type      = "web"
  redirect_uris = ["https://dashboard.example.com/authorization-code/callback"]

  group_name         = "app-internal-dashboard-access"
  signon_policy_name = "internal-dashboard-signon-policy"

  mfa_required             = true
  session_lifetime_minutes = 30
  network_zone_allowlist   = ["nzoXXXXXXXXXXXXXXXXX"]
}
```

See [`examples/basic`](examples/basic) for a runnable example.

## Providers

| Name | Version |
|------|---------|
| [okta/okta](https://registry.terraform.io/providers/okta/okta/latest) | >= 4.0.0 |

Configure the provider via environment variables — never inline
credentials in `.tf` files:

```bash
export OKTA_ORG_NAME=your-org
export OKTA_BASE_URL=okta.com
export OKTA_API_TOKEN=your-api-token
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `app_label` | Display label for the OIDC app | `string` | n/a |
| `app_type` | `web` \| `native` \| `browser` \| `service` | `string` | `"web"` |
| `grant_types` | OAuth 2.0 grant types | `list(string)` | `["authorization_code"]` |
| `redirect_uris` | Allowed OIDC redirect URIs | `list(string)` | `[]` |
| `post_logout_redirect_uris` | Allowed post-logout redirect URIs | `list(string)` | `[]` |
| `group_name` | Name of the app-scoped Okta group | `string` | n/a |
| `group_description` | Group description | `string` | see `variables.tf` |
| `signon_policy_name` | Name of the sign-on policy | `string` | n/a |
| `mfa_required` | Enforce MFA for this app's group | `bool` | `true` |
| `network_zone_allowlist` | Okta Network Zone IDs to restrict sign-on to | `list(string)` | `[]` |
| `session_lifetime_minutes` | Idle session lifetime (minutes) | `number` | `60` |

## Outputs

| Name | Description |
|------|-------------|
| `app_id` | Okta application ID |
| `client_id` | OAuth 2.0 client ID |
| `group_id` | App-scoped group ID |
| `signon_policy_id` | Sign-on policy ID |

## Notes

This is a portfolio/reference module — sanitized, no client- or
employer-specific configuration. It reflects patterns used in production
IAM work (Okta Admin Console, Identity Engine, Terraform Provider,
zero-trust network gating) but contains no proprietary detail.

## License

MIT — see [LICENSE](LICENSE).
