#!/bin/bash

ansible-galaxy collection install amazon.aws

sudo dnf install ansible -y

cd /home/ec2-user

git clone https://github.com/anilkumarpatnana/Roboshop-Ansible-V3.git

cd /home/ec2-user/Roboshop-Ansible-V3

git pull

ansible-playbook -e component=rabbitmq -e env=dev main.yaml