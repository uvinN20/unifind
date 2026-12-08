# UniFind Azure infrastructure

Provisions a single Ubuntu 24.04 AMD64 VM, resource group, network, subnet,
network security group, public IP and NIC. Cloud-init installs Docker and
Docker Compose. Application deployment is a separate step.

The default VM size (Standard_B2ls_v2) and region (southeastasia) are provisional.
Confirm SKU access, region policy, capacity, quota and current estimated cost
before applying. The existing CPU quota alone is not proof of SKU availability.

Use a trusted, isolated computer account. Never put Azure tokens, SSH private
keys, passwords, Terraform state or saved plans in this public repository.
The three providers Microsoft.Compute, Microsoft.Network and Microsoft.Storage
must be registered as appropriate. The AzureRM provider uses the authenticated
Azure CLI session and ARM_SUBSCRIPTION_ID.

## Review without provisioning

From this directory:
```sh
terraform fmt -check -recursive
terraform init
terraform validate
```

On the trusted machine, create a dedicated SSH key if needed; do not overwrite
an existing key. Copy terraform.tfvars.example to terraform.tfvars and set
the public key path and actual trusted public egress IPv4 address (/32).
The example address is documentation-only. SSH is restricted to that address;
HTTP, MongoDB and backend ports are not opened. For initial testing, use SSH
port forwarding. Configure HTTPS before public access and replace all demo
application passwords and JWT secrets.

With your own Azure subscription selected:
```sh
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
terraform plan -out=tfplan
```

Review the plan and cost estimates before explicitly approving any apply.
A plan is not proof that Azure will accept the deployment at apply time.
Do not apply until the user approves costs and configuration. VM disks and
public IPs may incur charges even when compute is deallocated. Preserve state
securely and back it up; move to a protected remote state backend before
multi-user automation. Do not place Owner credentials on shared lab accounts.
