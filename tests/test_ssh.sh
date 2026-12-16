#!/bin/bash

if ssh -o BatchMode=yes -o ConnectTimeout=5 \
	-o StrictHostKeyChecking=accept-new \
	khady@192.168.56.10 exit 2>/dev/null 2>&1;then
    echo "OK - SSH par clé fonctionnel"
    exit 0
else
    echo "FAIL - SSH par clé : connexion impossible"
    exit 1
fi
