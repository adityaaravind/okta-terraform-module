# Okta App + Zero-Trust Policy Provisioning Module
#
# Provisions an OIDC application scoped to its own Okta group, with a
# dedicated sign-on policy enforcing MFA and (optionally) network-zone
# restriction. Mirrors the "one app -> one group -> one policy" pattern
# used to avoid inheriting overly broad default org-wide sign-on rules.

resource "okta_app_oauth" "this" {
  label                      = var.app_label
  type                       = var.app_type
  grant_types                = var.grant_types
  redirect_uris              = var.redirect_uris
  post_logout_redirect_uris  = var.post_logout_redirect_uris
  token_endpoint_auth_method = var.app_type == "native" ? "none" : "client_secret_basic"
  consent_method             = "TRUSTED"
  pkce_required              = var.app_type == "native" || var.app_type == "browser"
}

resource "okta_group" "app_access" {
  name        = var.group_name
  description = var.group_description
}

resource "okta_app_group_assignment" "this" {
  app_id   = okta_app_oauth.this.id
  group_id = okta_group.app_access.id
}

resource "okta_policy_signon" "this" {
  name            = var.signon_policy_name
  status          = "ACTIVE"
  description     = "Sign-on policy for ${var.app_label}, scoped to ${var.group_name}."
  groups_included = [okta_group.app_access.id]
}

resource "okta_policy_rule_signon" "this" {
  policy_id           = okta_policy_signon.this.id
  name                = "${var.signon_policy_name}-default"
  status              = "ACTIVE"
  access              = "ALLOW"
  primary_factor      = "PASSWORD_IDP_ANY_FACTOR"
  mfa_required        = var.mfa_required
  mfa_prompt          = var.mfa_required ? "ALWAYS" : "DEVICE"
  session_idle        = var.session_lifetime_minutes
  session_lifetime    = var.session_lifetime_minutes * 4
  network_connection  = length(var.network_zone_allowlist) > 0 ? "ZONE" : "ANYWHERE"
  network_includes    = length(var.network_zone_allowlist) > 0 ? var.network_zone_allowlist : null
}
