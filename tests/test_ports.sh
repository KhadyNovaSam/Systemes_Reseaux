#!/bin/bash

IP="192.168.56.10"
OK=1

for port in 22 53 3389 6080; do
    if nc -z -w 3 "$IP" "$port" 2>/dev/null; then
        echo "OK - Port $port ouvert"
    else
        echo "FAIL - Port $port fermé"
        OK=0
    fi
done

if [ "$OK" -eq 1 ]; then
    exit 0
else
    exit 1
fi
