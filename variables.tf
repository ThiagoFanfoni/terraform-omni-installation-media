variable "name" {
  type        = string
  description = "Installation name"
  default     = "terraform"
}

variable "architecture" {
  type        = string
  description = "The image architecture. One of: `amd64`, `arm64`"
  default     = "amd64"
  nullable    = false

  validation {
    condition     = contains(["amd64", "arm64"], var.architecture)
    error_message = "The architecture must be amd64 or arm64"
  }
}

variable "bootloader" {
  type        = string
  description = "The bootloader to install. One of: `auto`, `uefi`, `bios` or `dual`."
  default     = "auto"
  nullable    = false

  validation {
    condition     = contains(["auto", "uefi", "bios", "dual"], var.bootloader)
    error_message = "The bootloader must be one of: auto, uefi, bios or dual"
  }
}

variable "cloud_platform" {
  type        = string
  description = <<-_EOT
    The platform determines the image format e.g. `aws`, `azure`, `gcp`, `vultr`.
    Omni rejects platforms it does not know.
  _EOT
  default     = null

  validation {
    condition     = var.cloud_platform == null ? true : contains(["aws", "azure", "gcp", "vultr"], var.cloud_platform)
    error_message = "The cloud_platform must be null or one of: aws, azure, gcp or vultr"
  }
}

variable "embedded_machine_config" {
  type        = string
  description = "A Talos machine configuration embedded into the media, as the configuration body itself."
  default     = null
}

variable "extensions" {
  type        = set(string)
  description = "Talos system extensions to pre-install, by full catalog name (e.g. `siderolabs/qemu-guest-agent`)."
  default     = null

  validation {
    condition = var.extensions == null ? true : alltrue([
      for i in var.extensions : can(regex("^[^/[:space:]]+/[^/[:space:]]+$", i))
    ])
    error_message = "Each extension must use the namespace/name format, for example siderolabs/qemu-guest-agent."
  }
}

variable "grpc_tunnel" {
  type        = bool
  description = <<-_EOT
    Configure Talos to tunnel SideroLink management traffic over `HTTP/2` instead of WireGuard's `UDP`.
    Leave unset to let Omni decide at download time. Only enable this when the network blocks UDP: the tunnel adds significant overhead.
  _EOT
  default     = null
}

variable "join_token" {
  type        = string
  description = "The ID of the join token machines booted from this media use. Leave unset to track whichever token is the Omni instance's default at download time."
  default     = null
}

variable "kernel_args" {
  type        = list(string)
  description = "Extra kernel arguments, one per element (e.g. `console=ttyS0`)"
  default     = null
}

variable "machine_labels" {
  type        = map(string)
  description = "Labels applied to every machine that joins Omni from media built with this preset."
  default     = null
}

variable "sbc" {
  type = object({
    overlay         = string
    overlay_options = optional(string)
  })
  description = <<-_EOT
      Builds the preset as a single-board-computer image using an overlay.
      Always produces a raw disk image. Conflicts with `cloud_platform`.
  _EOT
  default     = null

  validation {
    condition     = var.sbc == null ? true : try(length(trimspace(var.sbc.overlay)) > 0, false)
    error_message = "sbc.overlay must be a nonempty overlay name when sbc is set."
  }

  validation {
    condition     = var.sbc == null ? true : (var.sbc.overlay_options == null ? true : can(yamldecode(var.sbc.overlay_options)))
    error_message = "sbc.overlay_options must be null or valid YAML."
  }

  validation {
    condition     = var.sbc == null || var.cloud_platform == null
    error_message = "cloud_platform must be null when sbc is set."
  }
}

variable "secure_boot" {
  type        = bool
  description = "Build SecureBoot media."
  default     = false
  nullable    = false
}

variable "talos_version" {
  type        = string
  description = <<-_EOT
    The Talos version the media is built for, in semver format (e.g. `1.13.5`).
    Leave unset to track whichever version is the Omni instance's default at download time.
  _EOT
  default     = null
}

variable "download_token_ttl" {
  type        = string
  description = <<-_EOT
    How long the URL needs to keep working, as a Go duration (e.g. `1h`), for a factory that authenticates downloads with a token.
    Size it by when the consumer fetches, not when Terraform applies: a hypervisor that queues the download may start it long afterwards.
    Omni's default suits a fetch performed right away. Ignored by a factory that needs no token.
  _EOT
  default     = null
}

variable "image_format" {
  type        = string
  description = <<-_EOT
  The download format, for a bare-metal preset only. `iso` (the default) or `pxe` for an iPXE script URL.
  Anything else is a disk image suffix the image factory compresses to on demand, such as `raw.zst`, `raw.xz`, `qcow2` or `qcow2.gz`. `raw` is a shorthand for `raw.xz`; `qcow2` remains `qcow2`.
  Leave unset when `cloud_platform` or `sbc` is set, because those targets determine their own format.
  _EOT
  default     = null

  validation {
    condition     = var.image_format == null || (var.cloud_platform == null && var.sbc == null)
    error_message = "image_format must be null when cloud_platform or sbc is set."
  }
}
