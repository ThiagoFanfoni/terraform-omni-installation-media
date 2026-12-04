<!-- markdownlint-disable MD041 -->

![Terraform and Omni](.include/omni_terraform.png)
<!-- markdownlint-enable MD041 -->

# Terraform Omni Installation Media

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D%201.17-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform/install)

Terraform module for managing Omni installation media presets and resolving
download URLs for Talos Linux.

Configure installation media for bare-metal machines, supported cloud platforms,
or single-board computers. Customize the architecture, bootloader, system
extensions, kernel arguments, machine labels, and Secure Boot settings.

The module provides the download URL, authentication headers, filename, and image
metadata for use with an external downloader, hypervisor, or provisioning
workflow. Authenticated URLs may expire; set `download_token_ttl` to cover the
time until the consumer starts fetching the image. Use `storage_key` to identify
cached media because authentication tokens can change the URL between runs.

## Download installation media

After applying the configuration, display the download URL:

```shell
terraform output -raw download_url
```

Download the image with `curl`, using the filename and authenticated URL
returned by Omni:

```shell
curl --fail --location --retry 3 \
  --output "$(terraform output -raw filename)" \
  "$(terraform output -raw download_url)"
```

Run these commands from the applied Terraform configuration directory, such as
`examples/bare_metal` or `examples/cloud`. The download URL includes any required
factory authentication. Download the image before the URL expires; use
`download_token_ttl` to configure its lifetime.

<!-- BEGIN_TF_DOCS -->
<!-- markdownlint-disable -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17 |
| <a name="requirement_omni"></a> [omni](#requirement\_omni) | ~> 0.1 |

## Resources

| Name | Type |
| ---- | ---- |
| [omni_installation_media_preset.this](https://registry.terraform.io/providers/siderolabs/omni/latest/docs/resources/installation_media_preset) | resource |
| [omni_installation_media.this](https://registry.terraform.io/providers/siderolabs/omni/latest/docs/data-sources/installation_media) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_architecture"></a> [architecture](#input\_architecture) | The image architecture. One of: `amd64`, `arm64` | `string` | `"amd64"` | no |
| <a name="input_bootloader"></a> [bootloader](#input\_bootloader) | The bootloader to install. One of: `auto`, `uefi`, `bios` or `dual`. | `string` | `"auto"` | no |
| <a name="input_cloud_platform"></a> [cloud\_platform](#input\_cloud\_platform) | The platform determines the image format e.g. `aws`, `azure`, `gcp`, `vultr`.<br/>Omni rejects platforms it does not know. | `string` | `null` | no |
| <a name="input_download_token_ttl"></a> [download\_token\_ttl](#input\_download\_token\_ttl) | How long the URL needs to keep working, as a Go duration (e.g. `1h`), for a factory that authenticates downloads with a token.<br/>Size it by when the consumer fetches, not when Terraform applies: a hypervisor that queues the download may start it long afterwards.<br/>Omni's default suits a fetch performed right away. Ignored by a factory that needs no token. | `string` | `null` | no |
| <a name="input_embedded_machine_config"></a> [embedded\_machine\_config](#input\_embedded\_machine\_config) | A Talos machine configuration embedded into the media, as the configuration body itself. | `string` | `null` | no |
| <a name="input_extensions"></a> [extensions](#input\_extensions) | Talos system extensions to pre-install, by full catalog name (e.g. `siderolabs/qemu-guest-agent`). | `set(string)` | `null` | no |
| <a name="input_grpc_tunnel"></a> [grpc\_tunnel](#input\_grpc\_tunnel) | Configure Talos to tunnel SideroLink management traffic over `HTTP/2` instead of WireGuard's `UDP`.<br/>Leave unset to let Omni decide at download time. Only enable this when the network blocks UDP: the tunnel adds significant overhead. | `bool` | `null` | no |
| <a name="input_image_format"></a> [image\_format](#input\_image\_format) | The download format, for a bare-metal preset only. `iso` (the default) or `pxe` for an iPXE script URL.<br/>Anything else is a disk image suffix the image factory compresses to on demand, such as `raw.zst`, `raw.xz`, `qcow2` or `qcow2.gz`. `raw` is a shorthand for `raw.xz`; `qcow2` remains `qcow2`.<br/>Leave unset when `cloud_platform` or `sbc` is set, because those targets determine their own format. | `string` | `null` | no |
| <a name="input_join_token"></a> [join\_token](#input\_join\_token) | The ID of the join token machines booted from this media use. Leave unset to track whichever token is the Omni instance's default at download time. | `string` | `null` | no |
| <a name="input_kernel_args"></a> [kernel\_args](#input\_kernel\_args) | Extra kernel arguments, one per element (e.g. `console=ttyS0`) | `list(string)` | `null` | no |
| <a name="input_machine_labels"></a> [machine\_labels](#input\_machine\_labels) | Labels applied to every machine that joins Omni from media built with this preset. | `map(string)` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Installation name | `string` | `"terraform"` | no |
| <a name="input_sbc"></a> [sbc](#input\_sbc) | Builds the preset as a single-board-computer image using an overlay.<br/>Always produces a raw disk image. Conflicts with `cloud_platform`. | <pre>object({<br/>    overlay         = string<br/>    overlay_options = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_secure_boot"></a> [secure\_boot](#input\_secure\_boot) | Build SecureBoot media. | `bool` | `false` | no |
| <a name="input_talos_version"></a> [talos\_version](#input\_talos\_version) | The Talos version the media is built for, in semver format (e.g. `1.13.5`).<br/>Leave unset to track whichever version is the Omni instance's default at download time. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_architecture"></a> [architecture](#output\_architecture) | The image architecture. |
| <a name="output_bootloader"></a> [bootloader](#output\_bootloader) | The bootloader configured for the media. |
| <a name="output_download_url"></a> [download\_url](#output\_download\_url) | The download URL, including authentication credentials when required. Use storage\_key to identify cached media. |
| <a name="output_expires_at"></a> [expires\_at](#output\_expires\_at) | The estimated download URL expiration in RFC 3339 format, or null when it does not expire. |
| <a name="output_extensions"></a> [extensions](#output\_extensions) | The system extensions configured for the media. |
| <a name="output_filename"></a> [filename](#output\_filename) | The filename served by the image factory. |
| <a name="output_grpc_tunnel"></a> [grpc\_tunnel](#output\_grpc\_tunnel) | The configured gRPC tunnel setting, or null when Omni decides at download time. |
| <a name="output_headers"></a> [headers](#output\_headers) | Headers to include when fetching download\_url. |
| <a name="output_image_factory_host"></a> [image\_factory\_host](#output\_image\_factory\_host) | The host serving the installation media. |
| <a name="output_kernel_args"></a> [kernel\_args](#output\_kernel\_args) | The extra kernel arguments configured for the media. |
| <a name="output_machine_labels"></a> [machine\_labels](#output\_machine\_labels) | Labels applied to machines that join using this media. |
| <a name="output_platform"></a> [platform](#output\_platform) | The resolved Talos platform, such as metal or aws. Bare-metal and SBC images use metal. |
| <a name="output_preset_name"></a> [preset\_name](#output\_preset\_name) | The name of the managed installation media preset. |
| <a name="output_schematic_id"></a> [schematic\_id](#output\_schematic\_id) | The image factory schematic ID for the preset. |
| <a name="output_secure_boot_enabled"></a> [secure\_boot\_enabled](#output\_secure\_boot\_enabled) | Whether SecureBoot media is enabled. |
| <a name="output_storage_key"></a> [storage\_key](#output\_storage\_key) | An opaque identifier for the media that remains stable across download-token changes. Use it to key cached downloads. |
| <a name="output_talos_version"></a> [talos\_version](#output\_talos\_version) | The pinned Talos version, or null when the preset tracks the Omni instance's default. |
<!-- markdownlint-enable -->
<!-- END_TF_DOCS -->

## Trademark notice

Terraform is a trademark of HashiCorp, Inc. Omni and Talos Linux are products of
Sidero Labs, Inc.
This project is independent and is not affiliated with or endorsed by HashiCorp
or Sidero Labs.
