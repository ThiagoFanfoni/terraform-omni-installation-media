# Examples

Each example uses the module from this repository and manages a separate Omni
installation media preset.

| Example | Description |
| ------- | ----------- |
| [Bare metal](./bare_metal/main.tf) | Resolves an amd64 ISO for booting bare-metal machines. |
| [Cloud](./cloud/main.tf) | Resolves an amd64 AWS image for a cloud image import workflow. |

## Authentication

Configure the Omni provider through environment variables:

```shell
export OMNI_ENDPOINT="https://your-instance.omni.siderolabs.io"
export OMNI_SERVICE_ACCOUNT_KEY="<your-service-account-key>"
```

Set a Talos version available in your Omni instance, without a leading `v`:

```shell
export TF_VAR_talos_version="<supported-talos-version>"
```

Pinning the version also supports Omni instances that use a secondary image
factory.

## Run an example

From the repository root, select an example and apply its configuration:

```shell
cd examples/bare_metal
terraform init
terraform plan
terraform apply
```

For the AWS example, use `examples/cloud` instead.

Read the resulting download information:

```shell
terraform output -raw download_url
terraform output -json headers
terraform output -raw filename
terraform output -raw storage_key
```

Pass the URL and any returned headers to your downloader or image importer.
The examples request a download token lifetime of one hour. Use `storage_key`
as the cache identifier because authenticated URLs can change between runs.

## Clean up

Run the following command from the selected example directory to remove its
Omni preset:

```shell
terraform destroy
```
