#!/usr/bin/env bash
# healthcheck.sh - check disk, memory and CPU load on this machine

DISK_LIMIT=80        # warn above 80% disk used
MEM_LIMIT=80         # warn above 80% memory used
status=0             # 0 = all good, 1 = at least one warning

disk=$(df / --output=pcent | tail -1 | tr -dc '0-9')
mem=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')
load=$(cut -d' ' -f1 /proc/loadavg)
cores=$(nproc)

echo "$(date '+%F %T') disk=${disk}% mem=${mem}% load=${load} cores=${cores}"

if [ "$disk" -gt "$DISK_LIMIT" ]; then
  echo "WARNING: disk usage ${disk}% is above ${DISK_LIMIT}%"
  status=1
fi

if [ "$mem" -gt "$MEM_LIMIT" ]; then
  echo "WARNING: memory usage ${mem}% is above ${MEM_LIMIT}%"
  status=1
fi

if awk "BEGIN {exit !($load > $cores)}"; then
  echo "WARNING: load ${load} is higher than the ${cores} CPU cores"
  status=1
fi

exit $status
