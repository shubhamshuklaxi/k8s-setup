#!/bin/bash

# Function to get IP for a specific hostname
get_ip() {
    multipass list --format csv | grep -w "^$1" | cut -d, -f3
}

# Fetch IPs
MASTER_IP=$(get_ip "k8s-master")
WORKER1_IP=$(get_ip "k8s-worker-1")
WORKER2_IP=$(get_ip "k8s-worker-2")
WORKER3_IP=$(get_ip "k8s-worker-3")

# Generate the hosts.yaml file
cat <<EOF > hosts.yaml
all:
  children:
    k8s-master:
      hosts:
        k8s-master:
          ansible_host: ${MASTER_IP:-"NOT_FOUND"}

    k8s-clients:
      hosts:
        k8s-worker-1:
          ansible_host: ${WORKER1_IP:-"NOT_FOUND"}
        k8s-worker-2:
          ansible_host: ${WORKER2_IP:-"NOT_FOUND"}
        k8s-worker-3:
          ansible_host: ${WORKER3_IP:-"NOT_FOUND"}

  vars:
    ansible_user: ubuntu
EOF

echo "Ansible inventory 'hosts.yaml' has been updated with fresh IPs."
