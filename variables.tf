variable "project_id" {
  description = "The project ID to deploy to."
  type        = string
}

variable "org_id" {
  description = "The organization ID."
  type        = string
}

variable "region" {
  description = "The preferred region for deployment."
  type        = string
  default     = "us-central1"
}

variable "vpc_name" {
  description = "Name of the existing VPC to use. If empty, a new VPC will be created."
  type        = string
  default     = ""
}

variable "oidc_client_id" {
  description = "The Client ID for the OIDC provider."
  type        = string
  sensitive   = true
}

variable "oidc_client_secret" {
  description = "The Client Secret for the OIDC provider."
  type        = string
  sensitive   = true
}

variable "oidc_issuer_uri" {
  description = "The Issuer URI for the OIDC provider."
  type        = string
}

variable "oidc_user_claim" {
  description = "The JWT claim to use as the username."
  type        = string
  default     = "email"
}

variable "oidc_groups_claim" {
  description = "The JWT claim to use as the groups."
  type        = string
  default     = "groups"
}

variable "subnet_cidr" {
  description = "The CIDR block for the new subnet."
  type        = string
  default     = "10.0.0.0/24"
}
