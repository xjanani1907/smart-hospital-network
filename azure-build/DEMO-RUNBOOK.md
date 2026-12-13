# Azure demo runbook (Smart Hospital Network)

## A. Today: restart and rehearse (Cloud Shell, Bash)

1. Start the 3 VMs (about 3 minutes):
```
RG=rg-hospital
az vm start --ids $(az vm list -g $RG --query "[].id" -o tsv)
az vm list -d -g $RG --query "[].{name:name, ips:privateIps, power:powerState}" -o table
```
All 3 should say "VM running". If one fails with SkuNotAvailable / AllocationFailed, wait 10 minutes and retry (capacity issue on Azure's side).

2. Health check: services and routing came back after the restart:
```
rc(){ az vm run-command invoke -g $RG -n $1 --command-id RunShellScript --scripts "$2" --query "value[0].message" -o tsv | sed -n '/^\[stdout\]/,/^\[stderr\]/p' | sed '1d;$d'; }
rc vm-ehr "ss -ltn | grep -E '1433|1883|11112'"
rc vm-a   "ip rule show | grep 10.0.8.10"
rc vm-iot "ip rule show | grep 10.0.5.10"
```
Expect 3 LISTEN lines on vm-ehr and one "from ... lookup 200" line on each of the others.

3. Keep the VMs running until the demo (avoids the risk that they cannot start tomorrow because of capacity). Turn off tonight's 11 PM auto-shutdown; it costs about $0.75 overnight for all 3:
```
for v in vm-a vm-ehr vm-iot; do az vm auto-shutdown -g $RG -n $v --off -o none && echo "auto-shutdown off: $v"; done
```
After the demo, deallocate or delete (section D).

4. Rehearse section B once end to end.

## B. Demo order in the portal (about 10 minutes)

1. **Resource group** `rg-hospital` → Overview. Show everything is in one RG, one region, no public IPs on VMs, and no firewall (dropped for cost; NSGs do the enforcement).
2. **Virtual network** `vnet-hospital` → **Subnets**. The 12 subnets with the NSG column (one NSG per department = the VLANs from Packet Tracer).
3. **Topology**: Network Watcher → Monitoring → **Topology**, scope rg-hospital. Visual of VNet, subnets, NICs, VMs.
4. **NSG rules**:
   - `nsg-servers` → Inbound rules: Allow-EHR-SQL (1433), Allow-PACS-DICOM (11112), Allow-IoT-MQTT (1883), Deny-Guest-In, Allow-Bastion-SSH, Deny-All-In at 4000. Explain priority order and default deny.
   - `nsg-guest` → Outbound: Deny-Hospital-Out (10.0.0.0/16), Allow-Web-Out 80/443, Deny-All-Out.
   - `nsg-iot` → Outbound: only MQTT to EHR, Deny-Internet-Out.
5. **A VM**: `vm-ehr` → Networking: two private IPs (EHR 10.0.10.10, PACS 10.0.10.11), no public IP. Mention the 6-vCPU student quota and why each VM has 2 NICs (vm-a = ICU + Guest, vm-iot = IoT + Pharmacy).
6. **Live tests over Bastion** (Developer SKU = one session at a time; close one tab before opening the next):
   - vm-a → Connect → Bastion, user azureuser:
```
nc -zv -w5 10.0.10.10 1433                  # T1 ICU -> EHR: succeeded
nc -zv -w5 10.0.10.11 11112                 # T2 ICU -> PACS: succeeded
nc -zv -w5 -s 10.0.8.10 10.0.10.10 1433     # T4 Guest -> EHR: timed out (blocked)
```
   - Optional live capture (same session): `sudo timeout 10 tcpdump -ni any port 1433 & sleep 1; nc -zv -w5 10.0.10.10 1433`
   - vm-iot → Connect → Bastion:
```
nc -zv -w5 -s 10.0.5.10 10.0.10.10 1433     # T3 Pharmacy -> EHR: succeeded
nc -zv -w5 -s 10.0.5.10 10.0.2.10 22        # T5 Pharmacy -> ICU: timed out (blocked)
nc -zv -w5 10.0.10.10 1883                  # T6 IoT -> EHR MQTT: succeeded
curl -m 5 https://example.com               # T7 IoT -> Internet: timed out (blocked)
```
7. **IP flow verify** live: Network Watcher → Network diagnostics → IP flow verify. Do T4 (vm-a, nic-guest, Outbound, local port 50000, remote 10.0.10.10 port 1433) → "Access denied, Deny-Hospital-Out". Then T1 (allowed) if time allows.
8. **Effective security rules**: vm-a → Networking → nic-guest → Effective security rules. Shows the merged rule set Azure applies.
9. **Evidence off-portal**: the pcaps in Wireshark (laptop), IP flow verify screenshots, and the animation page replaying the CSVs.
10. **Cost control**: VM → Operations → Auto-shutdown; Cost Management → Cost analysis for rg-hospital; NAT Gateway and firewall removed.

Talking point: Packet Tracer VLAN + ASA ACLs → Azure subnets + NSGs; stateful, default deny, explicit deny rules so IP Flow Verify names the rule.

## C. Backup if Bastion misbehaves

Run the same tests from Cloud Shell without logging in:
```
RG=rg-hospital
az vm run-command invoke -g $RG -n vm-a --command-id RunShellScript --scripts "nc -zv -w5 10.0.10.10 1433; nc -zv -w5 -s 10.0.8.10 10.0.10.10 1433" --query "value[0].message" -o tsv
```

## D. After the demo

- Pause: `az vm deallocate --ids $(az vm list -g rg-hospital --query "[].id" -o tsv)`
- Or delete everything when the course is over: `az group delete -n rg-hospital --yes` (cannot be undone).
