
#!/bin/bash

if nslookup srv.glsi.lan 192.168.56.10 >/dev/null 2>&1; then
    echo "OK - DNS : srv.glsi.lan resolu"
    exit 0
else
    echo "FAIL - DNS : resolution impossible"
    exit 1
fi
