#!/bin/bash

IP="192.168.56.122"
if [[ ! -z $1 ]]; then
    IP=$1
fi 
echo $IP
ansible -u vagrant  --private-key ~/.vagrant.d/insecure_private_key -i $IP, all -a "docker version" | grep -A1 Client | grep -i version
ansible -u vagrant  --private-key ~/.vagrant.d/insecure_private_key -i $IP, all -a "docker compose version" | grep -i version
sleep 5
firefox http://$IP:8080 &
