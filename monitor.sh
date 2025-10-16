#!/bin/bash
# Login Security Monitor (Interactive)

read -p "Owner username: " OWNER
read -p "Trusted IPs (space-separated): " -a TRUSTED
read -p "Min failed attempts to alert [5]: " MIN_FAIL
MIN_FAIL=${MIN_FAIL:-5}

echo "Date: $(date)"

# Count success and fail from journalctl for Kali
SUCCESS=$(sudo journalctl -u ssh.service -o cat | grep -c "Accepted" 2>/dev/null)
FAIL=$(sudo journalctl -u ssh.service -o cat | grep -c "Failed" 2>/dev/null)

echo "Success: $SUCCESS  Fail: $FAIL"

echo "Brute-force IPs (> $MIN_FAIL fails):"
sudo journalctl -u ssh.service -o cat | grep "Failed password" | awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i+1)}' | sort | uniq -c | \
while read c ip; do [ "$c" -gt "$MIN_FAIL" ] && echo "  $ip tried $c times"; done

echo "Owner alerts (unauthorized IPs):"
sudo journalctl -u ssh.service -o cat | grep "Accepted password" | grep " $OWNER " | awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i+1)}' | sort -u | \
while read ip; do
  [[ " ${TRUSTED[*]} " =~ " $ip " ]] || echo "  $OWNER from $ip"
done
