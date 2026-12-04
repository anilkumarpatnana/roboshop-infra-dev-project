#!/bin/bash


# growpart /dev/nvme0n1 4

# lvextend -L +$20G /dev/mapper/RootVG-homeVol

# xfs_growfs /home




sudo dnf install -y dnf-plugins-core

sudo dnf config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo

sudo dnf install terraform -y