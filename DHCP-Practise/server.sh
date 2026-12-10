#!/usr/bin/env bash
set -eux

INT_IF=$(ip -o -4 addr show | awk '$4 ~ /^192\.168\.57\.10\// {print $2; exit}')
INT_IF=${INT_IF:-eth2}

EXT_IF=$(ip -o link show | awk -F': ' '$2 !~ /^(lo|eth0|'"$INT_IF"')$/ {print $2; exit}')
EXT_IF=${EXT_IF:-eth1}

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y isc-dhcp-server || true

sed -i "s/^INTERFACESv4=.*/INTERFACESv4=\"${INT_IF}\"/" /etc/default/isc-dhcp-server

if [ -f /etc/dhcp/dhcpd.conf ] && [ ! -f /etc/dhcp/dhcpd.conf.bak ]; then
  cp /etc/dhcp/dhcpd.conf /etc/dhcp/dhcpd.conf.bak
fi

cp /vagrant/dhcpd.conf /etc/dhcp/dhcpd.conf
dhcpd -t -cf /etc/dhcp/dhcpd.conf
systemctl restart isc-dhcp-server.service

sysctl -w net.ipv4.ip_forward=1
sed -i 's/^#\?net.ipv4.ip_forward=.*/net.ipv4.ip_forward=1/' /etc/sysctl.conf

iptables -t nat -C POSTROUTING -s 192.168.57.0/24 -o "$EXT_IF" -j MASQUERADE 2>/dev/null || \
  iptables -t nat -A POSTROUTING -s 192.168.57.0/24 -o "$EXT_IF" -j MASQUERADE