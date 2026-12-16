
#!/bin/bash

echo "======================================"
echo "     TESTS AUTOMATISES - GLSI.LAN"
echo "======================================"

TOTAL=0
REUSSIS=0
ECHECS=0

for test in test_dhcp.sh test_dns.sh test_ssh.sh test_ports.sh
do
    echo
    echo ">>> Execution de $test"

    TOTAL=$((TOTAL + 1))

    if bash "./$test"; then
        REUSSIS=$((REUSSIS + 1))
    else
        ECHECS=$((ECHECS + 1))
    fi
done

echo
echo "======================================"
echo "             BILAN FINAL"
echo "======================================"
echo "Tests executes : $TOTAL"
echo "Reussis        : $REUSSIS"
echo "Echoues        : $ECHECS"

if [ "$ECHECS" -eq 0 ]; then
    echo "RESULTAT : TOUS LES TESTS SONT REUSSIS"
    exit 0
else
    echo "RESULTAT : CERTAINS TESTS ONT ECHOUE"
    exit 1
fi

