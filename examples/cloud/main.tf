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

  name               = "example-aws"
  architecture       = "amd64"
  cloud_platform     = "aws"
  download_token_ttl = "1h"

  # The cloud platform determines the image format.
  machine_labels = {
    environment = "example"
    platform    = "aws"
  }
}

output "download_url" {
  description = "The authenticated AWS image download URL."
  value       = module.installation.download_url
  sensitive   = true
}

output "headers" {
  description = "Headers to include when downloading the AWS image."
  value       = module.installation.headers
  sensitive   = true
}

output "filename" {
  description = "The AWS image filename."
  value       = module.installation.filename
}

output "storage_key" {
  description = "The stable media identifier to use when caching the AWS image."
  value       = module.installation.storage_key
}
