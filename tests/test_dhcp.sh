#!/bin/bash

if ip -4 addr show | grep -q "192.168.56.50/24"; then
	echo "OK - DHCP : addresse 192.168.56.50 reçue"
	exit 0
else
	echo "FAIL - DHCP : addresse 192.168.56.50 absente "
	exit 1
fi
