variable "namespace" {
  type        = string
  description = "Namespace to install ArgoCD into."
  default     = "argocd"
}

variable "chart_version" {
  type        = string
  description = "argo-helm chart version (argo-cd). 10.20.13 ships Argo CD v3.6.7."
  default     = "10.20.13"
}

variable "external_url" {
  type        = string
  description = "Public URL for Argo CD (e.g. https://argocd.example.com). Used for redirects and callback URLs."
  default     = null
}

variable "sops_age_key_file" {
  type        = string
  description = "Path to Age keys.txt; creates a Secret and mounts it into the cmp-sops sidecar (SOPS_AGE_KEY_FILE). Gitignore. Empty = no Secret/volume (SOPS decrypt in cluster will fail)."
  default     = ""
}

variable "sops_age_secret_name" {
  type        = string
  description = "Kubernetes Secret name in the Argo CD namespace holding keys.txt for SOPS_AGE_KEY_FILE."
  default     = "argo-sops-age"
}

variable "cmp_sops_sidecar_image" {
  type        = string
  description = "CMP sops sidecar image (needs /bin/sh and sops on PATH). Default is the GHCR image built from images/argocd-cmp-sops."
  default     = "ghcr.io/chaosk/argocd-cmp-sops:3.13.3"
}

variable "oidc_issuer" {
  type        = string
  description = "Authentik OIDC issuer (e.g. https://authentik.example.com/application/o/<slug>/). Empty disables Dex→Authentik connector."
  default     = ""
}

variable "oidc_client_id" {
  type        = string
  description = "OAuth2 client ID from Authentik. Empty disables Dex→Authentik connector."
  default     = ""
}

variable "oidc_client_secret" {
  type        = string
  description = "OAuth2 client secret; stored in argocd-secret as dex.authentik.clientSecret. Empty disables Dex→Authentik connector."
  default     = ""
  sensitive   = true
}

variable "oidc_display_name" {
  type        = string
  description = "Dex connector display name in Argo CD UI."
  default     = "Authentik"
}

variable "oidc_requested_scopes" {
  type        = list(string)
  description = "OIDC scopes passed to Authentik via Dex (include groups for RBAC mapping)."
  default     = ["openid", "profile", "email", "groups"]
}

variable "rbac_policy_csv" {
  type        = string
  description = "Optional argocd-rbac-cm policy.csv (e.g. g, ArgoCD Admins, role:admin). Empty leaves chart default."
  default     = ""
}

variable "github_webhook_secret" {
  type        = string
  description = "GitHub webhook HMAC secret for /api/webhook (argocd_webhook_host). Stored in argocd-secret as webhook.github.secret."
  default     = ""
  sensitive   = true
}


variable "github_app_id" {
  type        = string
  description = "GitHub App ID for Argo CD notifications (service.github). Empty disables GitHub deployment reporting."
  default     = ""
}

variable "github_app_installation_id" {
  type        = string
  description = "Installation ID of the GitHub App on the target account/repos."
  default     = ""
}

variable "github_app_private_key_file" {
  type        = string
  description = "Path to the GitHub App private key (.pem). Stored in argocd-notifications-secret as github-privateKey."
  default     = ""
}

variable "github_deployments" {
  type = map(object({
    repo_url        = string
    image           = string
    environment     = optional(string, "production")
    environment_url = optional(string, "")
  }))
  description = <<-EOT
    Argo CD applications that report GitHub deployments, keyed by Application name. The deployed ref is the
    image tag of `image` (repo tags must match image tags). Selected via the ecksd.ee/app label set by the
    apps ApplicationSet.
  EOT
  default     = {}
}
