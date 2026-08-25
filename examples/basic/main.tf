terraform {
  required_providers {
    okta = {
      source  = "okta/okta"
      version = ">= 4.0.0"
    }
  }
}

# Configure via env vars, not literals:
#   OKTA_ORG_NAME, OKTA_BASE_URL, OKTA_API_TOKEN
provider "okta" {}

module "internal_dashboard_app" {
  source = "../../"

  app_label     = "Internal Dashboard"
  app_type      = "web"
  redirect_uris = ["https://dashboard.example.com/authorization-code/callback"]

  group_name          = "app-internal-dashboard-access"
  signon_policy_name  = "internal-dashboard-signon-policy"

  mfa_required             = true
  session_lifetime_minutes = 30

  # Restrict to a corporate network zone. Leave empty ([]) to allow any network
  # (still gated by MFA above) — e.g. for a public-facing customer app.
  network_zone_allowlist = ["nzoXXXXXXXXXXXXXXXXX"]
}

output "client_id" {
  value = module.internal_dashboard_app.client_id
}
