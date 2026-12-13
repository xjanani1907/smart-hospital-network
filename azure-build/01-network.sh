#!/usr/bin/env bash
# Step 1: resource group, VNet, all subnets. Free (VNets and subnets cost nothing).
set -e
source ./env.sh

az group create -n "$RG" -l "$LOC" --tags project=cn-hospital

az network vnet create -g "$RG" -n "$VNET" -l "$LOC" --address-prefixes 10.0.0.0/16

# Department subnets. --default-outbound false makes them "private subnets":
# no implicit Internet. We add a NAT Gateway briefly at VM-setup time for apt installs.
while read -r name prefix; do
  echo "Creating $name ($prefix)"
  az network vnet subnet create -g "$RG" --vnet-name "$VNET" -n "$name" \
    --address-prefixes "$prefix" --default-outbound false -o none
done <<'LIST'
snet-admin 10.0.1.0/24
snet-icu 10.0.2.0/24
snet-opd 10.0.3.0/24
snet-radlab 10.0.4.0/24
snet-pharmacy 10.0.5.0/24
snet-iot 10.0.6.0/24
snet-staff 10.0.7.0/24
snet-guest 10.0.8.0/24
snet-servers 10.0.10.0/24
snet-dmz 10.0.20.0/24
LIST

# Firewall subnets: names are mandatory, both must be at least /26. Empty subnets cost nothing,
# so we reserve them now and only create the firewall itself on test day (Tier 3).
az network vnet subnet create -g "$RG" --vnet-name "$VNET" -n AzureFirewallSubnet --address-prefixes 10.0.0.0/26 -o none
az network vnet subnet create -g "$RG" --vnet-name "$VNET" -n AzureFirewallManagementSubnet --address-prefixes 10.0.0.64/26 -o none

echo "== Verify =="
az network vnet subnet list -g "$RG" --vnet-name "$VNET" \
  --query "sort_by([], &addressPrefix)[].{name:name, prefix:addressPrefix, defaultOutbound:defaultOutboundAccess}" -o table
