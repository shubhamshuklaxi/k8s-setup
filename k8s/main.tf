terraform {
  required_providers {
    multipass = {
      source  = "larstobi/multipass"
      version = "~> 1.4.2"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5.0"
    }
  }
}

provider "multipass" {}
provider "local" {}

locals {
  # pathexpand is required to resolve the "~/" home directory shortcut
  ssh_key = trimspace(file(pathexpand("~/.ssh/id_esdsa.pub")))

  k8s_config = <<EOF
#cloud-config
ssh_authorized_keys:
  - ${local.ssh_key}
EOF
}

# 1. Create the temporary cloud-init file on your local disk
resource "local_file" "cloud_init_temp" {
  content  = local.k8s_config
  filename = "${path.module}/cloud_init.yaml"
}

# 2. Master VM
resource "multipass_instance" "master" {
  name           = "k8s-master"
  cpus           = 2
  memory         = "4GiB"
  disk           = "20GiB"
  cloudinit_file = local_file.cloud_init_temp.filename

  # Wait for the file to be written to disk before launching
  depends_on = [local_file.cloud_init_temp]
}

# 3. Worker VMs
resource "multipass_instance" "workers" {
  count          = 3
  name           = "k8s-worker-${count.index + 1}"
  cpus           = 2
  memory         = "2GiB"
  disk           = "20GiB"
  cloudinit_file = local_file.cloud_init_temp.filename

  # Wait for the file to be written to disk before launching
  depends_on = [local_file.cloud_init_temp]
}