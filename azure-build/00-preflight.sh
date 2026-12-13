#!/usr/bin/env bash
# Step 0: read-only checks. Creates nothing, costs nothing.
source ./env.sh

echo "== Subscription in use =="
az account show --query "{name:name, offer:user.type, id:id}" -o table

echo "== Region restrictions from policy (Student subs usually allow only a few regions) =="
az policy assignment list --query "[].{name:displayName, params:parameters}" -o json | grep -i -A20 "location" || echo "No location policy found (or not readable)"

echo "== vCPU quota in $LOC (look at 'Total Regional vCPUs' and 'Standard BS Family vCPUs') =="
az vm list-usage -l "$LOC" -o table | grep -Ei "Total Regional|BS Family|Name"

echo "== Is $VM_SIZE available in $LOC? Empty 'restrictions' = OK =="
az vm list-skus -l "$LOC" --size "$VM_SIZE" --resource-type virtualMachines \
  --query "[].{size:name, zones:locationInfo[0].zones, restrictions:restrictions[].reasonCode}" -o json
