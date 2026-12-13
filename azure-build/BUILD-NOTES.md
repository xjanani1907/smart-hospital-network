# Azure build notes (Tier 1, as built on 2026-11-09)

Region: centralindia. Resource group: rg-hospital. VNet: vnet-hospital 10.0.0.0/16, 12 subnets as in the brief (department subnets private, defaultOutbound=false).

## Deviations from the brief (and why)
- Quota: 6 regional vCPUs; B1s / B1ms / A1_v2 had no capacity in any allowed region (centralindia, austriaeast, koreacentral, malaysiawest, southeastasia).
  Only Standard_B2ats_v2 (2 vCPU, zone 1) worked, so Tier 1 runs on 3 VMs with 2 NICs each ("plan B", chosen by the team).
- Test 2 is ICU -> PACS (ICU is also allowed to PACS by policy) instead of Rad-Lab -> PACS.
- PACS is a second IP (10.0.10.11) on vm-ehr.
- Second NICs use policy routing (ip rule from <ip> table 200) so `nc -s <ip>` leaves via the right subnet.

## VMs and roles (IP -> role, for the animation page)
| VM | NIC | IP | Role / subnet |
|---|---|---|---|
| vm-ehr | nic-ehr | 10.0.10.10 | EHR (Servers) - nc listeners 1433, 1883 |
| vm-ehr | nic-ehr (ipconfig-pacs) | 10.0.10.11 | PACS (Servers) - nc listener 11112 |
| vm-a | nic-icu (eth0) | 10.0.2.10 | ICU |
| vm-a | nic-guest (eth1) | 10.0.8.10 | Guest |
| vm-iot | nic-iot (eth0) | 10.0.6.10 | IoT |
| vm-iot | nic-pharmacy (eth1) | 10.0.5.10 | Pharmacy |

Unused but created: nic-icu-radlab (10.0.4.10), nic-web1 (10.0.20.10, for Tier 2).

## Test results (all match policy; pcaps + tshark CSVs in evidence.zip)
| # | Test | Source -> Dest | Result | NSG rule (IP Flow Verify) | Captured on |
|---|---|---|---|---|---|
| 1 | ICU -> EHR 1433 | 10.0.2.10 -> 10.0.10.10 | Allowed | nsg-servers / Allow-EHR-SQL | vm-ehr |
| 2 | ICU -> PACS 11112 | 10.0.2.10 -> 10.0.10.11 | Allowed | nsg-servers / Allow-PACS-DICOM | vm-ehr |
| 3 | Pharmacy -> EHR 1433 | 10.0.5.10 -> 10.0.10.10 | Allowed | nsg-servers / Allow-EHR-SQL | vm-ehr |
| 4 | Guest -> EHR 1433 | 10.0.8.10 -> 10.0.10.10 | Blocked | nsg-guest / Deny-Hospital-Out | vm-a (source) |
| 5 | Pharmacy -> ICU 22 | 10.0.5.10 -> 10.0.2.10 | Blocked | nsg-icu / Deny-Pharmacy-In | vm-iot (source) |
| 6 | IoT -> EHR 1883 | 10.0.6.10 -> 10.0.10.10 | Allowed | nsg-servers / Allow-IoT-MQTT | vm-ehr |
| 7 | IoT -> Internet 443 | 10.0.6.10 -> 93.184.215.14 | Blocked | nsg-iot / Deny-Internet-Out | vm-iot (source) |

Blocking in Tier 1 is done by NSGs (no Azure Firewall yet), so in the animation a blocked packet should stop at the NSG / subnet edge, or label the "firewall" node as "NSG" until Tier 3.

## Other
- Bastion Developer deployed; login as azureuser works (one session at a time, no file transfer).
- Auto-shutdown 17:30 UTC on all VMs.
- NAT Gateway natgw-setup was for package installs; delete it after Tier 1 (commands in thread).

## Scope decision (2026-11-09)
- Tier 3 (Azure Firewall Basic + route tables) is DROPPED by the team because of cost. NSGs are the enforcement layer for the whole project; AzureFirewallSubnet / AzureFirewallManagementSubnet stay empty (free).
- Remaining Azure work: Tier 2 (DMZ nginx on vm-web1, public Load Balancer, failover test, VNet flow logs + Traffic Analytics), within the 6 vCPU quota.
