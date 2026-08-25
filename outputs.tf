output "app_id" {
  description = "Okta application ID."
  value       = okta_app_oauth.this.id
}

output "client_id" {
  description = "OAuth 2.0 client ID for the provisioned app."
  value       = okta_app_oauth.this.client_id
}

output "group_id" {
  description = "ID of the app-scoped Okta group."
  value       = okta_group.app_access.id
}

output "signon_policy_id" {
  description = "ID of the sign-on policy applied to the app group."
  value       = okta_policy_signon.this.id
}
