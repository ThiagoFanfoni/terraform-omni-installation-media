terraform {
  required_version = ">= 1.17"

  required_providers {
    omni = {
      source  = "siderolabs/omni"
      version = "~> 0.1"
    }
  }
}

# Uses OMNI_ENDPOINT and OMNI_SERVICE_ACCOUNT_KEY.
provider "omni" {}

module "installation" {
  source = "../.."

  name               = "example-bare-metal"
  architecture       = "amd64"
  image_format       = "iso"
  download_token_ttl = "1h"

  machine_labels = {
    environment = "example"
  }
}

output "download_url" {
  description = "The authenticated ISO download URL."
  value       = module.installation.download_url
  sensitive   = true
}

output "headers" {
  description = "Headers to include when downloading the ISO."
  value       = module.installation.headers
  sensitive   = true
}

output "filename" {
  description = "The ISO filename."
  value       = module.installation.filename
}

output "storage_key" {
  description = "The stable media identifier to use when caching the ISO."
  value       = module.installation.storage_key
}
