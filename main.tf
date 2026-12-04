resource "omni_installation_media_preset" "this" {
  architecture            = var.architecture
  bootloader              = var.bootloader
  embedded_machine_config = var.embedded_machine_config
  extensions              = var.extensions
  grpc_tunnel             = var.grpc_tunnel
  join_token              = var.join_token
  kernel_args             = var.kernel_args
  machine_labels          = var.machine_labels
  name                    = var.name
  sbc                     = var.sbc
  secure_boot             = var.secure_boot
  talos_version           = var.talos_version

  cloud = var.cloud_platform == null ? null : {
    platform = var.cloud_platform
  }
}

data "omni_installation_media" "this" {
  preset             = omni_installation_media_preset.this.name
  download_token_ttl = var.download_token_ttl
  format             = var.image_format
}

output "architecture" {
  description = "The image architecture."
  value       = omni_installation_media_preset.this.architecture
}

output "bootloader" {
  description = "The bootloader configured for the media."
  value       = omni_installation_media_preset.this.bootloader
}

output "platform" {
  description = "The resolved Talos platform, such as metal or aws. Bare-metal and SBC images use metal."
  value       = data.omni_installation_media.this.platform
}

output "download_url" {
  description = "The download URL, including authentication credentials when required. Use storage_key to identify cached media."
  value       = data.omni_installation_media.this.url
  sensitive   = true
}

output "storage_key" {
  description = "An opaque identifier for the media that remains stable across download-token changes. Use it to key cached downloads."
  value       = data.omni_installation_media.this.storage_key
}

output "headers" {
  description = "Headers to include when fetching download_url."
  value       = coalesce(data.omni_installation_media.this.headers, tomap({}))
  sensitive   = true
}

output "expires_at" {
  description = "The estimated download URL expiration in RFC 3339 format, or null when it does not expire."
  value       = data.omni_installation_media.this.expires_at
}

output "extensions" {
  description = "The system extensions configured for the media."
  value       = omni_installation_media_preset.this.extensions
}

output "kernel_args" {
  description = "The extra kernel arguments configured for the media."
  value       = omni_installation_media_preset.this.kernel_args
}

output "machine_labels" {
  description = "Labels applied to machines that join using this media."
  value       = omni_installation_media_preset.this.machine_labels
}

output "filename" {
  description = "The filename served by the image factory."
  value       = data.omni_installation_media.this.filename
}

output "grpc_tunnel" {
  description = "The configured gRPC tunnel setting, or null when Omni decides at download time."
  value       = omni_installation_media_preset.this.grpc_tunnel
}

output "secure_boot_enabled" {
  description = "Whether SecureBoot media is enabled."
  value       = omni_installation_media_preset.this.secure_boot
}

output "talos_version" {
  description = "The pinned Talos version, or null when the preset tracks the Omni instance's default."
  value       = data.omni_installation_media.this.talos_version
}

output "preset_name" {
  description = "The name of the managed installation media preset."
  value       = omni_installation_media_preset.this.name
}

output "schematic_id" {
  description = "The image factory schematic ID for the preset."
  value       = data.omni_installation_media.this.schematic_id
}

output "image_factory_host" {
  description = "The host serving the installation media."
  value       = data.omni_installation_media.this.image_factory_host
}
