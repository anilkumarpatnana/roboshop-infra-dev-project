#!/bin/bash

sudo dnf install ansible -y

cd /home/ec2-user

git clone https://github.com/anilkumarpatnana/Roboshop-Ansible-V3.git

cd Roboshop-Ansible-V3.git

git pull

ansible-playbook -e component=mongodb -e env=dev main.yaml