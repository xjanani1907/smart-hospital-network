# Short technical script: slides 6 to 16

Each slide is about 30 to 40 seconds of speaking. Technical words are explained in brackets.

---

**Slide 6: Proposed method**
"We followed five steps: list the departments, write the security rules, build, test, and fix. We tested three things: what should work, what should be blocked, and what happens when a device fails. Part A is Packet Tracer, where we configured Cisco devices. Part B is Azure, where VLANs became subnets and firewall rules became NSG rules."

**Slide 7: Packet Tracer network**
"In the centre are two Layer 3 core switches (switches that can also route). Each department switch has two uplinks, one to each core. Spanning Tree blocks one uplink to stop loops, and opens it if the other fails. The two cores are joined by an EtherChannel (two cables acting as one). Above them are the ASA firewall, the DMZ web portal, and the edge router to the Internet."

**Slide 8: VLANs and IP plan**
"Each department has its own VLAN, so departments are separated. The VLAN number is in the IP address: VLAN 20, ICU, is 10.10.20.0/24. In every VLAN, .1 is the gateway. That .1 is shared by both core switches using HSRP (a backup gateway protocol). SW1 is Active with priority 110, and SW2 is Standby with 100. If SW1 fails, SW2 takes over .1 and the PCs don't notice."

**Slide 9: Security policy**
"Staff PCs can reach the servers, the web portal and the cloud site. IoT, Wi-Fi, the DMZ server and the Internet cannot reach patient data. These rules are checked in three places: ACLs (permit/deny lists) on the core switches for IoT and Wi-Fi, the ASA firewall for the DMZ, and the WAN_IN ACL on the edge router for Internet traffic."

**Slide 10: Azure network**
"In Azure we made one virtual network, 10.0.0.0/16, with a subnet for each department. Each subnet has an NSG (Azure's firewall rules). Azure handles routing, DHCP and DNS for us. Our student account allowed only 3 VMs, so each VM has two network cards in two departments. That way, 3 VMs act as 6 devices."

**Slide 11: Azure NSG rules**
"Departments can reach the patient-records server only on port 1433, and the IoT sensor only on port 1883. Guest, IoT-to-Internet, and Pharmacy-to-ICU are blocked. NSG rules are checked lowest number first. The last rule, Deny-All-In at priority 4000, blocks anything we didn't allow. This is called default deny."

**Slide 12: Technology used**
"For switching we used VLANs, trunks, Spanning Tree and EtherChannel. For routing we used inter-VLAN routing and OSPF, which shares routes automatically. HSRP gives the backup gateway. ACLs, the ASA and NSGs give security. DHCP gives every device its IP address automatically. For voice, IP phones register with Cisco CME, and QoS gives voice calls priority."

**Slide 13: Packet Tracer results**
"All 24 checks passed. PCs got IP addresses from DHCP, staff reached the servers, the web portal opened, and phone 1001 called 1002. IoT, Wi-Fi, the DMZ and the Internet were blocked from patient data. Then we switched off the main core switch while a ping was running. About 5 pings were lost, then SW2 took over and the ping continued."

**Slide 14: Azure results**
"We ran 7 tests on real VMs. The 4 allowed connections worked, and the 3 blocked ones got no reply. For proof, we recorded the packets with tcpdump. An allowed connection shows the TCP handshake: SYN, SYN-ACK, ACK. A blocked one shows only SYN with no reply. Azure's IP flow verify tool also named the exact rule that allowed or blocked each test."

**Slide 15: Conclusion and future work**
"Both builds worked. The network is separated, secure, and survives a switch failure. Our main lesson is that you must test what should be blocked, not just what works. In future we would add a real encrypted VPN, put the firewall in the Internet path, limit IoT traffic, and add more VMs in Azure."

**Slide 16: References**
"These are the 14 papers we studied. Thank you, ma'am."
