# Technical presentation script: slides 6 to 16

Each slide has a spoken script with the technical detail first, then one short example to make it click. Lines marked ⚠️ cover things the slide or report does not confirm, so only say them if you have checked.

---

## Slide 6: Proposed method

"We followed the same five-step method for both builds. First, we listed the departments: Admin, ICU, OPD, Radiology-Lab and Pharmacy, plus medical IoT, IP phones, Wi-Fi, a server farm and a public web portal. Second, we wrote the security policy as a table of source, destination and decision, so every test had an expected result before we built anything. Third, we built the network. Fourth, we tested three things: allowed paths, blocked paths, and failover. Fifth, we fixed whatever failed and repeated steps three to five until everything passed.

Part A is the on-premises build in Cisco Packet Tracer, where we configured the devices ourselves: VLANs, HSRP, OSPF, ACLs, an ASA firewall and a DMZ. We verified it with ping, the browser and IOS `show` commands.

Part B is the same hospital in Microsoft Azure. There are no switches or routers to configure there, so we configured policy instead: each VLAN became a subnet, and each firewall rule became an NSG rule. We verified it with netcat for the connection test, tcpdump for packet capture, and Network Watcher's IP flow verify.

Testing what should be blocked found 11 problems in our first Packet Tracer build. Three of them were real security holes."

*Example:* like a building inspection. You check that the doors open for staff, that they stay locked for strangers, and that the fire exit works when the main door is jammed.

---

## Slide 7: Architecture, Packet Tracer network

"We used a **collapsed core** design. This means the core and distribution layers are combined in two Layer 3 switches, Core-Dist-SW1 and Core-Dist-SW2, which are Cisco 3560s. We chose this because a hospital of this size does not need four separate switches, but it still needs two for redundancy.

Each department has its own Cisco 2960 access switch with **two uplinks, one to each core**, and both uplinks are **802.1Q trunks** carrying all VLANs. Two uplinks create a Layer 2 loop, so **Spanning Tree (PVST+)** keeps one uplink forwarding and blocks the other. That is the dashed line on the slide. If the active uplink fails, STP unblocks the backup.

The two cores are joined by two gigabit links bundled into one **LACP EtherChannel, Port-channel 1**. If one cable fails, the logical link stays up, and STP does not block half of it.

Above the cores is **Hosp-ASA-FW, an ASA 5505**. It has an inside zone and a **DMZ** where the public web portal sits at 172.16.10.10. Above that is **Hosp-Edge-RTR, a 2911**, which connects to the ISP router at 203.0.113.1 and to a simulated Azure site on 192.168.10.0/24. The edge router also runs **Cisco CME** for the IP phones, and the **WAN_IN** ACL that filters inbound Internet traffic. The three servers, EHR, DHCP/DNS and PACS/Syslog, sit on their own server farm switch in VLAN 99, connected to both cores."

*Example:* like a hospital with two staircases from every ward to the central lobby. One staircase is roped off so people do not walk in circles, and it opens if the other collapses.

---

## Slide 8: One VLAN per department

"Every department gets its own VLAN and its own /24 subnet, and the third octet matches the VLAN ID. So VLAN 20 is ICU, 10.10.20.0/24. VLAN 60 is medical IoT, VLAN 70 is the **voice VLAN** for the IP phones, VLAN 80 is Wi-Fi, VLAN 99 is the server farm, and VLAN 101 is the transit link to the firewall. Each VLAN is a separate broadcast domain, so traffic between departments has to be routed. That is where we apply security.

Routing between VLANs is done by **SVIs**, switched virtual interfaces, on both core switches. In every VLAN, **.2 is SW1's SVI and .3 is SW2's SVI**.

PCs cannot use two gateways, so we used **HSRP**. Both switches share a **virtual IP, the .1 address**, and a virtual MAC. SW1 has **priority 110 and is Active**. SW2 has **priority 100 and is Standby**. They exchange hellos, and if SW2 stops hearing SW1, it takes over the .1 address. **Preempt** is on, so SW1 takes the role back when it recovers. The PCs get .1 as their gateway from DHCP and never notice which switch is answering.

The DMZ uses 172.16.10.0/24 behind the ASA. The ISP link is a /30, which gives exactly two hosts for a point-to-point link. The simulated cloud site is 192.168.10.0/24. Everything inside is private RFC 1918 addressing."

*Example:* two receptionists share one desk phone number, the .1. Callers always dial the same number, whichever receptionist is on duty.

---

## Slide 9: Security policy

"Our policy has five allowed flows and four blocked ones. Department PCs may reach the servers and each other, the simulated Azure site, and the DMZ portal over HTTP. IoT and Wi-Fi devices may reach only the Internet and the cloud site.

These rules are enforced in three places.

**First, on the core switches.** **ACL-IOT-ISOLATE** on VLAN 60 and **ACL-WIFI-ISOLATE** on VLAN 80 are extended ACLs. They permit DHCP and DNS, deny every hospital subnet, then permit everything else so the Internet still works. We placed them on the VLAN interfaces at the core, close to the source, and on both cores, so isolation still holds after a failover. ⚠️ Our materials do not record the exact ACL lines or direction. Inbound on the SVI is the logical placement, so check it before stating it.

**Second, on the ASA.** **INSIDE_ACL** lets hospital users reach the portal on TCP 80. The **ASA security levels** are inside 100 and DMZ 50, so the DMZ cannot start connections inward. On top of that, **DMZ_IN** only lets the web server reply. We enabled **ICMP inspection** so ping replies get back through the stateful firewall.

**Third, on the edge router.** **WAN_IN** only accepts traffic from the simulated Azure subnet and replies to traffic the hospital started. Everything else from the Internet is dropped.

One honest note: Internet-bound traffic is filtered by WAN_IN on the edge router, not by the ASA."

*Example:* three checkpoints in a hospital: guards at the ward doors (core ACLs), the main security desk with a logbook (the stateful ASA), and the gate guard on the street (WAN_IN).

---

## Slide 10: Architecture, Azure network

"In Azure we built one virtual network, **vnet-hospital, 10.0.0.0/16, in Central India**, with **12 subnets**. There are ten /24 department subnets, for example ICU 10.0.2.0/24, IoT 10.0.6.0/24, Guest 10.0.8.0/24, Servers 10.0.10.0/24 and DMZ 10.0.20.0/24, plus two subnets reserved for Azure Firewall.

The mapping from Packet Tracer is direct. A VLAN becomes a subnet, and the ASA and ACLs become an **NSG, a Network Security Group, on every department subnet**. OSPF and the core switches are replaced by Azure's built-in gateway at .1 and its automatic **system routes**. DHCP and DNS are provided by the platform. HSRP, STP, EtherChannel and QoS have no meaning here, because Azure handles routing and redundancy inside its own fabric. The subnets are private, so no VM reaches the Internet unless a rule and a path allow it. None of the VMs has a public IP. We log in through **Azure Bastion**.

Our student subscription allowed only **6 vCPUs**, and the only VM size available was **Standard_B2ats_v2 with 2 vCPUs**, so we could run exactly **3 Ubuntu VMs**. To still test six roles, each VM has **two NICs in two different subnets**. vm-a is ICU and Guest, vm-iot is IoT and Pharmacy, and vm-ehr carries the EHR at 10.0.10.10 and PACS as a second IP at 10.0.10.11. This is still a fair test, because NSG rules are applied per subnet. Traffic from the guest NIC is judged by nsg-guest, exactly as if it came from a separate PC. The dashed subnets, Admin, OPD, Rad-Lab, Staff and DMZ, have their NSGs in place but no VM."

*Example:* one actor wearing two ID badges for two rooms. The door guard checks the badge, not the face.

---

## Slide 11: Azure NSG rules

"Every NSG rule matches on five fields, called the 5-tuple: source, source port, destination, destination port and protocol. Each rule also has a **priority from 100 to 4096**, and **the lowest number is checked first**. The first rule that matches wins.

Every NSG has two shared rules: **Allow-Bastion-SSH at priority 100**, and **Deny-All-In at 4000**. Deny-All-In is important. Azure's default rules actually allow all traffic inside the VNet, which would make it a flat network again. Our rule at 4000 overrides that, so the policy is **default deny**: anything we forgot is blocked. In total we have 10 NSGs and 21 policy rules.

The policy rules are least privilege, one port to one server. Departments reach the EHR only on **TCP 1433**, the SQL port. ICU, OPD and Rad-Lab reach PACS only on **TCP 11112**, the DICOM port. IoT reaches the EHR only on **TCP 1883**, the MQTT port, and nothing else, not even the Internet. Guest is blocked from the whole hospital by an **outbound** rule, Deny-Hospital-Out, so the traffic is stopped as it leaves the guest subnet. Pharmacy is blocked from ICU because departments share data through the servers, so an infected Pharmacy PC cannot spread into ICU.

NSGs are also **stateful**, so return traffic is allowed automatically. For traffic between two subnets, both the source subnet's outbound rules and the destination subnet's inbound rules must allow it.

This policy differs slightly from Packet Tracer, and we say so openly. In Packet Tracer, IoT is fully blocked from the EHR and departments can talk to each other. In Azure, IoT is allowed on port 1883 only, and Pharmacy to ICU is blocked."

*Example:* a guest list checked from the top down. If your name is not on it, the last line says "everyone else, no entry".

---

## Slide 12: Technology used

"Here is the full stack.

**Switching:** VLANs with 802.1Q trunks, PVST+ for loop prevention, and an LACP EtherChannel between the cores.

**Routing:** inter-VLAN routing using SVIs on the 3560s, and OSPF between the two cores and the edge router. The cores form OSPF neighbours only on VLAN 99 and VLAN 101. The department VLANs are **passive interfaces**, so they are still advertised but send no hellos. That fixed unstable adjacencies we saw early on. There are also static routes: to the DMZ via the ASA, from the ASA back to the hospital via the HSRP virtual IP, and a default route to the ISP.

**Redundancy:** HSRP with preempt.

**Security:** extended ACLs, the ASA with a DMZ, and Azure NSGs.

**Services:** one DHCP server at 10.10.99.11 serves every VLAN. The core SVIs forward DHCP broadcasts to it using **ip helper-address**. The same server does DNS, and Syslog collects logs at 10.10.99.12.

**Voice and QoS:** Cisco CME on the edge router, with phones 1001 and 1002 on voice VLAN 70. Phones learn the call-manager address through DHCP and pull their configuration over TFTP. Ports **trust DSCP** so voice keeps its priority marking, and IoT traffic is marked **DSCP 8**, low priority, at the core.

**Azure:** VNet, NSGs, Ubuntu 22.04 VMs, Bastion and Network Watcher. Our **packet-replay.html** page turns the real Azure captures into a Packet Tracer-style animation."

*Example:* each protocol is a hospital department with one job: OSPF is the live floor map, HSRP is the backup receptionist, and DHCP is the admissions desk handing out room numbers.

---

## Slide 13: Packet Tracer results

"All 24 checks passed. Going down the slide:

**DHCP:** PC-ICU received 10.10.20.10, gateway 10.10.20.1 and DNS 10.10.99.11 through the helper address.

**Reachability:** department PCs ping the EHR, DHCP and PACS servers and the cloud site at 192.168.10.10 and .20. The replies show **TTL 127**, which means exactly one routed hop at the core.

**Firewall:** the DMZ portal at http://172.16.10.10 loads through the ASA.

**VoIP:** phone 1001 calls 1002 through CME on the voice VLAN.

**Blocked paths:** IoT pinging the EHR returns unreachable, and Wi-Fi, the DMZ server and the ISP router all fail to reach inside. In our first build, IoT, the DMZ and the Internet could all reach the EHR. We found that only because we tested the blocked paths, and we fixed it by applying the IoT ACL and adding DMZ_IN and WAN_IN.

**Failover:** we ran `ping -t 10.10.99.10` from PC-ICU and shut down every port on Core-Dist-SW1. About **five pings were lost**. Then SW2 became HSRP Active for all 10 VLANs and the replies continued. A single uplink failure also lost about five pings while STP unblocked the backup. One EtherChannel cable failing lost nothing, because Po1 stayed up on the other link. When SW1 came back, preempt made it Active again.

Failover also exposed one last bug. The ASA's return route pointed at SW1's own address, 10.10.101.2, so the DMZ broke when SW1 died. We changed it to the virtual IP, 10.10.101.1."

⚠️ Say "about five lost pings" or "a few seconds". Do not quote exact seconds, because Packet Tracer timing is not real-time.

*Example:* a fire drill. We actually cut the main power and timed how long the backup generator took to start.

---

## Slide 14: Azure results

"We ran 7 tests on real VMs, and all 7 matched the policy. Tests 1 to 3 are ICU to EHR on 1433, ICU to PACS on 11112, and Pharmacy to EHR on 1433. Test 6 is IoT to EHR on 1883. All four connected. Test 4, Guest to EHR, test 5, Pharmacy to ICU on port 22, and test 7, IoT to the Internet on 443, all timed out.

Each result has three independent pieces of evidence. First, the **netcat result**: we ran `nc -z -w5`, which reports connected or timed out. Second, a **tcpdump packet capture**, saved as a pcap and as a tshark CSV. Third, **IP flow verify** in Network Watcher, which names the exact NSG rule that decided. For example, test 4 is denied by **Deny-Hospital-Out on nsg-guest**.

In the captures, an allowed flow shows the full **TCP three-way handshake**, SYN, SYN-ACK and ACK, followed by a clean FIN close. A blocked flow shows only **repeated SYNs with no reply**. That is what an NSG silent drop looks like: the sender is never told no, it just times out. We captured the blocked tests on the source VM, because a dropped packet never reaches the destination. In test 7, the DNS lookup works first, because Azure DNS at 168.63.129.16 is a platform service, and then the SYNs to port 443 get no reply."

⚠️ The report says the retries are "about one second apart". Check the timestamps in your CSV before you say that, because Linux normally doubles the gap between retries.

*Example:* knocking on a door. An allowed flow is a knock, the door opens, and you shake hands. A blocked flow is knocking five times with no answer.

---

## Slide 15: Conclusion and future work

"In Packet Tracer, we built ten VLANs, HSRP with an LACP EtherChannel, OSPF, an ASA with a DMZ, DHCP, DNS, Syslog, VoIP and DSCP QoS. All 24 checks passed, and losing a whole core switch cost about five pings. In Azure, the same policy runs on 12 subnets with 10 default-deny NSGs, and all 7 tests matched, each proved by a capture and IP flow verify. Our biggest lesson is that a network is finished only when it has been tested against what it should refuse and the failures it should survive.

Each future-work item maps to a known limitation.

**A real IPsec site-to-site VPN.** The cloud link in Packet Tracer is routed and filtered, but not encrypted.

**Putting the edge router behind the ASA's outside interface.** Right now, Internet traffic is filtered only by the stateless WAN_IN ACL.

**IoT rate limiting with policing on real hardware.** Packet Tracer does not support the `police` command.

**A web portal in the Azure DMZ, behind a load balancer.** The DMZ subnet exists but has no web server yet.

**More VMs**, so the Admin, OPD, Rad-Lab and Staff rules are tested with real traffic, not just configured."

*Example:* the building passed inspection. The next upgrades are an armoured cable to the backup site (IPsec), and moving the street gate behind the main security desk.

---

## Slide 16: References

"These are the 14 papers from our literature survey. Liu et al. gave us the VLAN, OSPF, HSRP and ACL core and the failover test method. MediNet is the closest design to ours. The IoT papers are why IoT is isolated, and Anwar and Gao shaped our firewall and cloud choices. Thank you, ma'am. We're happy to take questions."
