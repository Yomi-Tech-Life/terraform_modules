# Terraform AWS Infrastructure

This directory is a Terraform root configuration for a small AWS environment in
`us-east-1`. It describes networking, EC2 instances, IAM users, and S3 buckets.
Terraform files are grouped by topic; despite the directory name, this
configuration currently declares resources directly rather than exposing a
reusable child module.

## What the configuration creates

### Networking (`vpc.tf`)

- A VPC with CIDR range `10.0.0.0/16`.
- A public subnet (`10.0.1.0/24`) and a private subnet (`10.0.2.0/24`).
- An Internet Gateway and a public route table that routes internet-bound
  traffic through that gateway.
- A private route table with no internet or NAT route. Instances in the private
  subnet therefore do not have direct internet access through this configuration.
- A security group used by `web3` and `DB1`.

The security group currently allows all protocols from `105.127.11.112/32` and
from the VPC CIDR, allows HTTP (port 80) from anywhere, and allows all outbound
traffic. The fixed IP may no longer be yours. Before using this configuration
for a real workload, replace the broad all-protocol rule with only the required
ports; restrict SSH (TCP port 22) to your current trusted IP (`your-ip/32`).
Keep public HTTP access only if the web server is meant to be public.

### EC2 (`ec2.tf` and `vpc.tf`)

- `web1` and `web2` are declared in `ec2.tf`. They use a subnet ID and security
  group ID written directly in the file.
- `web3` is declared in `vpc.tf`, uses the public subnet created by this
  configuration, and requests a public IP address.
- `DB1` is declared in `vpc.tf` and uses the private subnet. It does not request
  a public IP and has no direct internet route in this configuration.
- All four instances use AMI `ami-0547ecbf0e9b4aeb5`, instance type
  `var.my-instance-type`, and the existing EC2 key pair `LT3tierapplication`.

The AMI must be available and appropriate for the AWS region and instance
architecture. The key pair must already exist in the AWS account. The hard-coded
subnet and security group for `web1` and `web2` must exist in `us-east-1` and
belong to the same VPC. Prefer references to resources managed here when those
instances are meant to use this configuration's network.

### IAM (`iam.tf`)

Creates IAM users `ololade` and `michael` under the `/system/` path. No
permissions or policies are attached to these users by this configuration.

### S3 (`s3.tf`)

Declares two S3 buckets:

- `mys3`, without a bucket name explicitly set in this file.
- `mynews3`, with the fixed bucket name `my-tf-test-bucket-abayomi-4567`.

S3 bucket names are globally unique. Check the plan and bucket availability
before applying. Review and configure bucket security, versioning, encryption,
and public-access settings according to your requirements.

## Inputs and outputs

`variable.tf` declares:

| Variable | Default | Purpose |
| --- | --- | --- |
| `my-instance-type` | `t3.micro` | EC2 instance size |
| `client_name` | `default` | Prefix used in VPC and security-group tags/names |
| `managed_by` | `devops` | Resource tag value |

The local `terraform.tfvars` file can override these values. It is intentionally
ignored by Git so local settings are not published accidentally.

The configuration defines these outputs:

- `my_web1_public_ip`: public IP of `web1`.
- `my_web2_instance_id`: instance ID of `web2`.
- `my_web3_public_ip` and `my_web3_private_ip`: addresses of `web3`.
- `my_db1_private_ip`: private address of `DB1`.

## Run safely

Run these commands from this directory:

```sh
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

Read the plan before applying it. `terraform plan` previews changes; it does not
create the resources. Applying can create billable AWS resources and IAM users:

```sh
terraform apply
```

After a successful apply, inspect outputs with:

```sh
terraform output
```

To remove resources managed by this configuration, `terraform destroy` is
destructive. Review its plan carefully before confirming.

## Local files and Git

`.gitignore` excludes `.terraform/`, Terraform state and plan files, and local
`.tfvars` files. State files can contain sensitive infrastructure data and
should not be committed. `.terraform.lock.hcl` is retained so Terraform can use
the recorded provider version consistently.
