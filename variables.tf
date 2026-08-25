variable "app_label" {
  description = "Display label for the OIDC application in the Okta admin console."
  type        = string
}

variable "app_type" {
  description = "Okta app_oauth type. One of: web, native, browser, service."
  type        = string
  default     = "web"

  validation {
    condition     = contains(["web", "native", "browser", "service"], var.app_type)
    error_message = "app_type must be one of: web, native, browser, service."
  }
}

variable "grant_types" {
  description = "OAuth 2.0 grant types enabled for the app."
  type        = list(string)
  default     = ["authorization_code"]
}

variable "redirect_uris" {
  description = "Allowed OIDC redirect URIs. Required for web/browser app types."
  type        = list(string)
  default     = []
}

variable "post_logout_redirect_uris" {
  description = "Allowed post-logout redirect URIs."
  type        = list(string)
  default     = []
}

variable "group_name" {
  description = "Name of the Okta group created for this app's assigned users."
  type        = string
}

variable "group_description" {
  description = "Description for the app-scoped Okta group."
  type        = string
  default     = "Managed by Terraform. Grants access to the associated OIDC application."
}

variable "signon_policy_name" {
  description = "Name of the sign-on policy applied to the app group."
  type        = string
}

variable "mfa_required" {
  description = "Whether the sign-on policy enforces MFA (possession factor) for this app group."
  type        = bool
  default     = true
}

variable "network_zone_allowlist" {
  description = "Optional list of Okta Network Zone IDs to restrict sign-on to (zero-trust network gating). Empty list disables the restriction."
  type        = list(string)
  default     = []
}

variable "session_lifetime_minutes" {
  description = "Idle session lifetime, in minutes, enforced by the sign-on policy rule."
  type        = number
  default     = 60
}
