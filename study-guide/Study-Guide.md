# Study Guide: Secure Smart Hospital Network
### Cisco Packet Tracer + Microsoft Azure (Computer Networks, 23CSE302)

Team: Saketh Aryan Amineni (BL.SC.U4CSE24245), Cherukuri Sri Nithya (BL.SC.U4CSE24210), M. Janani Sree (BL.SC.U4CSE24227)

---

## How to use this guide

This guide starts from zero. If you read it in order, each section builds on the one before it.

| If you have... | Read |
|---|---|
| 1 day before the viva | Sections 1, 3, 4, 8 and 10 |
| 2 hours | Section 10 (revision notes), then the "Top 25" in Section 8 |
| 15 minutes | Section 10.1 (the one-page summary) and 10.6 (numbers to remember) |

**Two kinds of information are mixed in this guide, and they are marked so you never confuse them:**

- **🏥 Our project:** a fact taken from your own materials. You can state it confidently.
- **📘 General theory:** standard Computer Networks knowledge that explains *why* things work. It is true in general, but it is not a claim about what you configured. Use it to explain, never to claim extra work.
- **⚠️ Check:** something that is missing, unclear, or inconsistent in your materials. Section 0.2 lists all of them in one place.

### 0.1 Sources this guide is based on

Everything about the project comes from these files in the project folder:

1. `hospital-report/main.tex` (the final Overleaf report, 14 references)
2. `hospital-report/Smart-Hospital-Network.pptx` (the final 18-slide deck, including speaker notes)
3. `hospital-report/TODO-checklist.md` (open items and viva warnings)
4. `hospital-report/images/azure-replay-topology.png` (screenshot of the packet replay page)
5. The uploaded **"Hospital Network on Azure: Project Report"** PDF (13 pages, Nov 11 2026). It has more Azure detail than main.tex (NAT gateway, source routing, pcap sizes, rule counts, demo script).
6. The uploaded **project proposal deck** ("Design and Simulation of a Smart Hospital Network using Cisco Packet Tracer", course code 23CSE302).
7. Uploaded **Packet Tracer screenshots** (topology views, `show standby brief`, the failover ping).

I could **not** open the `.pkt` file itself (Packet Tracer files are encrypted), and the exact CLI configurations (the full `show running-config` of each device) are not in the materials. So any command shown as "typical syntax" in this guide is an illustration of how such a feature is configured, **not** a copy of your configuration.

### 0.2 Missing, unclear or inconsistent information (read this before the viva)

These are the gaps I found. For each one, know the answer or check it in the `.pkt` before you present.

| # | Item | What the materials say | What to do |
|---|---|---|---|
| 1 | **Ping from a hospital PC to the DMZ portal** | The security table says `INSIDE_ACL` lets hospital users "open the portal on port 80 **and may use ping**". But the results section says "the web portal page loads **but a ping to the portal fails**. This is correct." These two statements disagree. | On the ASA run `show access-list INSIDE_ACL` and actually ping 172.16.10.10 from PC-ICU. Then say whichever is true. Most likely the "ping" in INSIDE_ACL means ping to other outside destinations (for example the ISP and the simulated Azure site), and ICMP to the portal is not allowed. |
| 2 | **NAT** | Not in the report. The checklist says it "was never checked". The proposal promised NAT. | Run `show running-config \| include nat` on Hosp-Edge-RTR. If there is no NAT, be ready to explain why pings to 203.0.113.1 still work (see Section 5.9). |
| 3 | **ACL exact lines and direction** | Names and purpose of each ACL are given (ACL-IOT-ISOLATE, ACL-WIFI-ISOLATE, INSIDE_ACL, DMZ_IN, WAN_IN), but not the actual permit/deny lines or whether they are applied `in` or `out`. | Open each device and note the lines. Most likely the IoT and Wi-Fi ACLs are applied **inbound** on the VLAN 60 and VLAN 80 SVIs of both cores (that is the logical place; see 5.6). |
| 4 | **OSPF area and router IDs** | Not stated. A screenshot shows an OSPF neighbour "Nbr 1.1.1.1" on Core-Dist-SW2, so at least one router ID is 1.1.1.1. | Run `show ip ospf` and `show ip protocols`. Most likely a single area 0. |
| 5 | **Spanning Tree mode and PortFast** | Report says PVST+. It does not say whether PortFast, Rapid PVST+, or a chosen root bridge were configured. | Run `show spanning-tree summary` on a core. Know which switch is root for each VLAN. |
| 6 | **How WAN_IN allows "replies"** | Says "only the simulated Azure subnet and replies to hospital traffic may come in" but not how (for example `established` for TCP, `echo-reply` for ICMP). | Check the lines with `show access-lists WAN_IN`. |
| 7 | **Devices missing from the report's device table** | Screenshots show a **DMZ-SW** (2960) between the ASA and the web portal, and an **Azure-VNet-SW** (2960) connecting the two simulated Azure servers. The table lists "ISP-Router, Azure-VPN-GW: Cisco 2911 and router"; the screenshot shows both are 2911s. The IP phones are model **7960**. | Know these devices exist. Optionally add them to the table. |
| 8 | **Number of end devices** | The checklist mentions "15 extra PCs/printers". Screenshots show roughly 3 PCs plus a printer per department, and one laptop in ICU. | Count them in the `.pkt` so you can answer "how many devices?". |
| 9 | **Spanning-tree failover timing** | "About 5 pings lost" for both the uplink failure and the core failure. No seconds are given. | Do not quote seconds. Say "about five lost pings, a few seconds, in the simulator". Packet Tracer timing is not real time. |
| 10 | **SYN retry spacing in Azure** | The report says the blocked tests show "the first SYN and four retries about one second apart". Linux normally doubles the retry gap (1 s, 2 s, 4 s…). | Open the test4/test5 CSV and look at `frame.time_relative` before you say "one second apart". |
| 11 | **Replay page version** | The screenshot in the report still shows "Tier 1 / Tier 2" labels and "web1, web2 behind public LB" in the DMZ box, and "Rad-Lab: NIC only". The Azure report says those labels were removed in the final page. | Use the final page in the demo and retake the screenshot. If asked about "web1/web2", say it was the planned Tier 2, never built. |
| 12 | **Rad-Lab in Azure** | main.tex says Rad-Lab has "no VM". The Azure PDF adds that a spare NIC `nic-icu-radlab` (10.0.4.10) exists but is **not attached** to any VM. Same for `nic-web1` (10.0.20.10) in the DMZ. | Both statements are true together. Say "no VM; a spare NIC exists but is unattached". |
| 13 | **Syslog from Core-Dist-SW2** | Only SW1 and the edge router were seen sending logs. | Say exactly that. |
| 14 | **Proposal vs final project** | The proposal promised 8 VLANs, rate-limited IoT, NAT, Firewall/IPS, WLC, Auto-QoS, RFID and a VPN. The final build has 10 VLANs, no rate limiting (PT does not support `police`), NAT unverified, no IPS, no WLC, no Auto-QoS, no RFID, and a *simulated* VPN. | Be ready to explain each change (Section 8, "tricky questions"). |
| 15 | **Measured QoS effect** | DSCP trust and marking are configured and `trust dscp` was verified, but no test measured that voice actually got priority under load. | Say "configured and verified as configured, not performance-tested". |
| 16 | **Faculty name** | The title page still says `[Faculty name]`. | Fill it in. |
| 17 | **References** | 14 references. Refs 1, 4 and 6 have no page numbers; ref 10 came from a scanned PDF. | Fine for a viva. Know that 002 and 007 were duplicates, hence 14 not 15. |

---

# 1. Fundamentals

This section assumes you know nothing. By the end you should understand what a network is, how data moves, and why a hospital needs a special design.

## 1.1 What is a computer network?

📘 A **computer network** is a group of devices (computers, phones, printers, servers, sensors) connected so they can exchange data. The data is broken into small pieces called **packets**. Each packet carries a header (like the address on an envelope) and a payload (the letter inside).

**Analogy:** A network is a postal system. Your computer writes a letter (data), puts it in an envelope with a "to" and "from" address (header), and the postal system (switches and routers) delivers it.

## 1.2 The layered model (OSI and TCP/IP)

📘 Networking is split into **layers**, so each layer can do one job and trust the layer below it. You must know these layers because every feature in our project lives on one of them.

| OSI layer | Name | What it does | Address / unit | Our project uses it for |
|---|---|---|---|---|
| 7 | Application | Programs talk (web, DNS, DHCP, SIP, MQTT) | Data | HTTP portal, DNS, DHCP, Syslog, MQTT, DICOM, SQL ports |
| 6 | Presentation | Format, encryption | Data | (not used directly) |
| 5 | Session | Manage conversations | Data | (not used directly) |
| 4 | Transport | End-to-end delivery, ports | Segment (TCP) / Datagram (UDP) | TCP ports 1433, 1883, 11112, 22, 80, 443; TCP handshake in captures |
| 3 | Network | Routing between networks | Packet, **IP address** | IP plan, inter-VLAN routing, OSPF, static routes, ACLs, NSGs |
| 2 | Data Link | Delivery inside one LAN | Frame, **MAC address** | Switches, VLANs, 802.1Q trunks, STP, EtherChannel, HSRP virtual MAC |
| 1 | Physical | Cables, signals, radio | Bits | Copper links, Wi-Fi radio |

The **TCP/IP model** squeezes these into four layers: Link (1+2), Internet (3), Transport (4), Application (5-7).

**Memory trick (top to bottom):** "**A**ll **P**eople **S**eem **T**o **N**eed **D**ata **P**rocessing".

**Why this matters in the viva:** if someone asks "Is a VLAN Layer 2 or 3?" (Layer 2), "Is an ACL Layer 3 or 4?" (an *extended* ACL checks Layer 3 addresses and Layer 4 ports), "At which layer does HSRP work?" (it provides a Layer 3 gateway address with a Layer 2 virtual MAC; the HSRP messages themselves are UDP), you can place each feature quickly.

## 1.3 IP addresses and subnets

📘 An **IPv4 address** is 32 bits, written as four numbers from 0 to 255, for example `10.10.20.10`.

A **subnet** is a block of addresses that sit on the same local network. It is written with a **prefix length**, for example `10.10.20.0/24`:

- `/24` means the first 24 bits are the **network part**, and the last 8 bits are the **host part**.
- 8 host bits give 2⁸ = 256 addresses. Two are reserved: the **network address** (`.0`) and the **broadcast address** (`.255`). So 254 usable hosts.
- The **subnet mask** for /24 is `255.255.255.0`.

| Prefix | Mask | Total addresses | Usable (normal LAN) | Used in our project for |
|---|---|---|---|---|
| /16 | 255.255.0.0 | 65,536 | 65,534 | Azure VNet `10.0.0.0/16` |
| /24 | 255.255.255.0 | 256 | 254 | Every department VLAN and every Azure subnet |
| /26 | 255.255.255.192 | 64 | 62 | Azure firewall subnets (10.0.0.0/26, 10.0.0.64/26) |
| /30 | 255.255.255.252 | 4 | 2 | Edge router to ISP link `203.0.113.0/30` |

**Why /30 for the ISP link?** A point-to-point link only ever has two devices (our edge router and the ISP router). /30 gives exactly two usable addresses, so no addresses are wasted.

**Private vs public addresses.** 📘 Some ranges are reserved for private use and are never routed on the public Internet (RFC 1918): `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`. 🏥 Our hospital uses `10.10.x.x` (departments), `172.16.10.0/24` (DMZ) and `192.168.10.0/24` (simulated cloud), all private. Azure uses `10.0.0.0/16`, also private.

📘 `203.0.113.0/24` is a special block reserved **for documentation and examples** (called TEST-NET-3). 🏥 We used it as the "Internet" address of the ISP link. That was a sensible choice, because it can never clash with a real public address.

**Default gateway.** 📘 A device can talk directly only to devices in its own subnet. To reach any other subnet, it sends the packet to its **default gateway**, which is a router (or Layer 3 switch) interface in its own subnet. 🏥 In our design the gateway is always the `.1` address of the subnet, and that `.1` is a *virtual* address shared by two switches (HSRP, explained later).

## 1.4 MAC addresses, switches and routers

📘 A **MAC address** is a 48-bit hardware address burned into each network card (e.g. `00:1A:2B:3C:4D:5E`). It is used for delivery **inside one LAN**.

📘 A **switch** (Layer 2) connects devices in the same LAN. It learns which MAC address lives on which port, and forwards frames only to the right port.

📘 A **router** (Layer 3) connects *different* networks. It reads the destination IP address and looks it up in its **routing table** to decide where to send the packet.

📘 A **Layer 3 switch** (multilayer switch) is a switch that can also route. It is faster than a router for routing between LANs inside a building, because routing is done in hardware. 🏥 Our two core switches (Cisco 3560) are Layer 3 switches.

**Analogy:** A switch is the receptionist on one floor who knows which room each person sits in. A router is the post office that knows which building (network) to send a letter to.

## 1.5 How a packet actually travels (a full example)

🏥 PC-ICU (10.10.20.10) pings the EHR server (10.10.99.10).

1. PC-ICU compares the destination with its own subnet. 10.10.99.10 is **not** in 10.10.20.0/24, so it must go to the gateway 10.10.20.1.
2. PC-ICU uses **ARP** (Address Resolution Protocol) to ask "who has 10.10.20.1?". The *active HSRP switch* (Core-Dist-SW1) answers with the **virtual MAC address**.
3. PC-ICU sends the frame to that virtual MAC, tagged in VLAN 20, up its uplink to the core.
4. Core-Dist-SW1 receives it on its VLAN 20 SVI, looks up 10.10.99.10 in its routing table, and finds it is directly connected on VLAN 99.
5. It decreases the **TTL** (Time To Live) by 1 and sends the packet out into VLAN 99 to the Server-Farm-SW, which delivers it to the EHR server.
6. The EHR server replies the same way in reverse, using its own gateway 10.10.99.1.

🏥 Proof from your screenshot: the replies show `TTL=127`. PCs in Packet Tracer start with TTL 128 (like Windows). 128 − 1 = 127 means exactly **one routing hop** (the core switch). This shows inter-VLAN routing happened at the core, with no extra router in the path. This is a nice detail to mention in the viva.

## 1.6 Why a hospital network is special

🏥 From the report's background section, a hospital network carries very different traffic at once:

| Traffic | Example | What it needs |
|---|---|---|
| Patient records | Doctor opens a record in the **EHR** | High security, always available |
| Medical images | Radiology sends X-rays/scans to **PACS** | Large files, needs bandwidth |
| Voice | Nurse calls the ICU on an IP phone | Low delay, priority |
| Monitoring | Patient monitor and sensors (IoT) | Must work, but devices are weak and risky |
| Guests | Visitor phone on Wi-Fi | Internet only, never clinical systems |
| Public website | Hospital web portal | Reachable from outside, but must not reach inside |

So the network must do **three things** (this is your problem statement; memorise it):

1. **Keep working** (redundancy): if a cable or switch fails, doctors can still reach patient records.
2. **Keep things apart** (segmentation and security): guest Wi-Fi or an IoT sensor must never reach the patient database.
3. **Treat important traffic first** (QoS): a voice call or an ICU alert matters more than a file download.

## 1.7 The problem with a flat network

📘 A **flat network** puts every device in one LAN, in one subnet. 🏥 The report explains why this fails all three goals:

- **Security:** every device can talk to every other device, so one infected machine can spread across the whole hospital.
- **Availability:** if the single gateway dies, everything stops.
- **Performance:** broadcasts from every device reach every other device, and there is no way to prioritise.

**Analogy:** A flat network is a hospital with no walls and one door. A visitor can walk straight into the ICU, and if the door jams, nobody gets in or out.

## 1.8 The core ideas of our solution, in one paragraph

🏥 We split the hospital into **VLANs** (one per department, like separate wards with locked doors). We placed two **Layer 3 core switches** in the middle that route between the VLANs and back each other up using **HSRP** (two receptionists sharing one desk phone number). Every department switch has **two uplinks**, with **Spanning Tree** stopping loops. The two cores are joined by an **EtherChannel** (two cables acting as one). **OSPF** shares routes automatically. **ACLs** and a **Cisco ASA firewall** with a **DMZ** decide who may talk to whom. **DHCP, DNS, Syslog, VoIP and QoS** provide services. Then we rebuilt the same idea in **Microsoft Azure**, where VLANs became **subnets** and firewall rules became **Network Security Group (NSG)** rules, and proved it with **packet captures** and **IP flow verify**.

## 1.9 Network design concepts you need

📘 **Hierarchical (three-tier) design.** Cisco's classic campus model has three layers:

- **Access layer:** where end devices plug in (department switches).
- **Distribution layer:** aggregates access switches, applies policy, routes between VLANs.
- **Core layer:** high-speed backbone between distribution blocks.

📘 **Collapsed core.** In a small or medium network the core and distribution layers are combined into one pair of switches. 🏥 We used a **collapsed core**: Core-Dist-SW1 and Core-Dist-SW2 do both jobs. That is why their names say "Core-Dist". The checklist warns: say "**collapsed core/distribution (2 switches, not 4)**".

📘 **Redundancy vs single point of failure.** A **single point of failure (SPOF)** is any one device or link whose failure stops the network. Good design removes SPOFs by doubling important parts. 🏥 We doubled the core switches, the uplinks, and the core-to-core link.

📘 **Defense in depth.** Security in several layers, so if one fails, another still protects. 🏥 We filter in three places: core switch ACLs, the ASA firewall, and the edge router ACL.

📘 **Least privilege.** Every device gets only the access it needs, nothing more. 🏥 In Azure, Pharmacy cannot reach ICU because it does not need to.

📘 **Default deny (whitelisting).** Everything is blocked unless explicitly allowed. 🏥 Every Azure NSG ends with `Deny-All-In` at priority 4000.

## 1.10 Cloud networking fundamentals

📘 **Cloud computing** means renting computing resources (VMs, networks, storage) from a provider such as Microsoft Azure, instead of buying hardware.

📘 In the cloud you do **not** configure physical switches or routers. The provider runs them. You get **software-defined networking (SDN)**: you describe what you want (address ranges, rules) and the platform makes it happen.

🏥 That is why the report says: "In Azure we configured **policy, not devices**."

| Physical world (Packet Tracer) | Cloud (Azure) |
|---|---|
| You plug cables and configure each switch | You define a virtual network in a web portal or CLI |
| VLAN separates departments | Subnet separates departments |
| Router routes between VLANs | Azure routes between subnets automatically (system routes) |
| Firewall/ACL filters traffic | Network Security Group (NSG) filters traffic |
| You install DHCP/DNS servers | Azure provides DHCP and DNS |
| You build redundancy (HSRP, STP) | Azure provides it inside the platform |

---

# 2. Key Terminologies

Each term has: **What** it is, **Why** it exists, **How** it works, and **In our project** (where relevant). Terms are grouped by topic, in the order you will meet them.

## 2.1 Hospital and application terms

**EHR (Electronic Health Record).** *What:* a digital system that stores every patient's medical history. *Why:* doctors need records instantly, anywhere in the hospital. 🏥 *In our project:* `EHR-DB-Srv` at 10.10.99.10 in Packet Tracer; `vm-ehr` at 10.0.10.10, listening on TCP 1433, in Azure.

**PACS (Picture Archiving and Communication System).** *What:* a server that stores and shares medical images (X-ray, CT, MRI). *Why:* images are large and must be shared between radiology and doctors. 📘 PACS uses the **DICOM** standard. 🏥 `PACS-Syslog-Srv` at 10.10.99.12 in Packet Tracer (shared with Syslog); a second IP 10.0.10.11 on vm-ehr, listening on TCP 11112, in Azure.

**DICOM (Digital Imaging and Communications in Medicine).** 📘 The standard format and protocol for medical images. Registered port **104**, and **11112** is the commonly used non-privileged alternative. 🏥 Our Azure rule `Allow-PACS-DICOM` allows TCP 11112.

**OPD.** Outpatient Department (patients who visit without being admitted).

**ICU.** Intensive Care Unit (most critical patients).

**IoT (Internet of Things).** *What:* small networked devices such as patient monitors and temperature sensors. *Why it matters:* they are useful but usually weak in security (old software, default passwords, no updates). 🏥 The literature survey's main IoT lesson: "IoT devices are useful, but they are the weakest devices on the network", so we isolate them in VLAN 60.

**MQTT (Message Queuing Telemetry Transport).** 📘 A lightweight publish/subscribe messaging protocol widely used by IoT sensors. Port **1883** (unencrypted) or 8883 (over TLS). 🏥 In Azure, IoT may send readings to the EHR server on TCP 1883 only (`Allow-IoT-MQTT`).

**TCP 1433.** 📘 The default port of Microsoft SQL Server. 🏥 Used to represent "the EHR database" in Azure (`Allow-EHR-SQL`).

## 2.2 Addressing terms

**IP address, subnet, prefix, mask, default gateway, network and broadcast address.** Explained in Section 1.3.

**ARP (Address Resolution Protocol).** 📘 Finds the MAC address that belongs to an IP address inside a LAN. A device broadcasts "Who has 10.10.20.1?" and the owner replies with its MAC.

**TTL (Time To Live).** 📘 A counter in every IP packet. Each router decreases it by 1. If it reaches 0 the packet is dropped. This stops packets looping forever. 🏥 Your ping replies show TTL=127, which means one hop.

**ICMP (Internet Control Message Protocol).** 📘 The protocol used by `ping` (Echo Request, type 8; Echo Reply, type 0) and for error messages like "Destination unreachable". 🏥 Most Packet Tracer tests use ping.

**Ping.** 📘 Sends ICMP echo requests and waits for replies. "Request timed out" means no reply came back. "Destination host unreachable" means a router said it cannot deliver. 🏥 Test 17 (IoT to clinical) shows "Unreachable"; others show "Fails"/timed out.

## 2.3 Switching (Layer 2) terms

**VLAN (Virtual LAN).** *What:* a logical LAN created inside a switch. Devices in different VLANs cannot talk directly, even if they are on the same physical switch. *Why:* segmentation without buying separate switches. *How:* each switch port is assigned a VLAN number; the switch keeps a separate MAC table and broadcast domain per VLAN. 🏥 Ten VLANs: 10, 20, 30, 40, 50, 60, 70, 80, 99, 101.

**Analogy:** VLANs are separate WhatsApp groups. Everyone is on the same phone network (the same switch), but a message in the "ICU" group never shows up in the "Guest" group.

**Broadcast domain.** 📘 The set of devices that receive a broadcast frame. Each VLAN is its own broadcast domain, so a broadcast storm in Guest Wi-Fi does not reach the ICU.

**Access port.** 📘 A switch port that belongs to exactly one data VLAN, connected to an end device. Frames are sent untagged.

**Trunk port.** 📘 A port that carries **many VLANs** over one cable, used between switches. Each frame is **tagged** with its VLAN number.

**IEEE 802.1Q.** 📘 The standard for VLAN tagging. It inserts a 4-byte tag (containing a 12-bit VLAN ID, so up to 4094 usable VLANs) into the Ethernet frame. The **native VLAN** is the one VLAN whose frames travel untagged on a trunk (VLAN 1 by default). 🏥 All access-to-core uplinks are 802.1Q trunks carrying all VLANs.

**Voice VLAN.** 📘 A second VLAN on an access port, used only by an IP phone. The PC plugged into the phone uses the data VLAN; the phone tags its own traffic with the voice VLAN. *Why:* one cable per desk, but voice is still separated and can be prioritised. 🏥 `show vlan brief` on SW-ICU shows Fa0/1 in VLAN 20 (data) and VLAN 70 (voice).

**Switching loop and broadcast storm.** 📘 If two switches are connected by two paths, a broadcast frame can circle forever, multiplying until the network collapses. Ethernet frames have no TTL, so nothing stops them. This is why redundancy at Layer 2 needs Spanning Tree.

**STP (Spanning Tree Protocol, IEEE 802.1D).** *What:* a protocol that finds loops and **blocks** redundant ports, leaving a loop-free tree. *How:* switches exchange **BPDUs** (Bridge Protocol Data Units), elect a **root bridge** (lowest bridge ID = priority + MAC), and every other switch keeps only its best path to the root. Other paths are put in **blocking** state. If the active path fails, a blocked port moves through listening → learning → forwarding. 🏥 Every access switch has two uplinks; STP keeps one forwarding and one blocked.

**PVST+ (Per-VLAN Spanning Tree Plus).** 📘 Cisco's version of STP that runs a **separate spanning tree per VLAN**. That allows different VLANs to use different uplinks (load sharing). 🏥 Our build uses PVST+ (⚠️ whether Rapid-PVST+ or PortFast was enabled is not stated).

**RSTP (Rapid STP, 802.1w).** 📘 A faster version that converges in about 1-2 seconds instead of the 30-50 seconds of classic STP. Cisco's per-VLAN version is **Rapid PVST+**. Know this as the main "improvement" answer.

**PortFast.** 📘 Makes an access port go straight to forwarding (skipping listening/learning), because an end device cannot create a loop. Used on PC/phone ports.

**Orange link in Packet Tracer.** 🏥 Your check 1 says "No red links. Orange links are Spanning Tree backups". In Packet Tracer, an orange/amber link light on a switch port means the port is in blocking (or not yet forwarding) state.

**EtherChannel.** *What:* bundles several physical links into **one logical link**. *Why:* more bandwidth, and if one cable fails the logical link stays up. Also, STP sees the bundle as **one** link, so it does not block half of it. 🏥 Two gigabit cables between the cores are bundled as **Port-channel 1 (Po1)**.

**LACP (Link Aggregation Control Protocol, IEEE 802.3ad / 802.1AX).** 📘 The open standard protocol that negotiates an EtherChannel. Modes: **active** (starts negotiation) and **passive** (only responds). The alternative is **PAgP** (Cisco-proprietary, modes desirable/auto), or a static bundle ("on"). 🏥 We used LACP. Output: `Po1(SU)` means **S** = Layer 2, **U** = in use; members `(P)` = bundled in port-channel; `(D)` = down.

## 2.4 Routing (Layer 3) terms

**Routing table.** 📘 A list of known networks and how to reach each (next hop, outgoing interface). Shown with `show ip route`. Codes: `C` connected, `L` local, `S` static, `O` OSPF, `S*` default route.

**Inter-VLAN routing.** 📘 Routing between VLANs. Because each VLAN is a separate subnet, a Layer 3 device must route between them. Three ways:
1. A separate router interface per VLAN (wasteful).
2. **Router-on-a-stick**: one router port with sub-interfaces on a trunk (cheap but a bottleneck).
3. **SVIs on a Layer 3 switch** (fast, hardware routing). 🏥 **We used this.**

**SVI (Switched Virtual Interface).** 📘 A virtual Layer 3 interface on a switch for one VLAN, e.g. `interface Vlan20` with IP 10.10.20.2. It acts as a router interface for that VLAN. 🏥 Each core switch has an SVI for every VLAN: SW1 is `.2`, SW2 is `.3`.

**Static route.** 📘 A route typed in manually: "to reach network X, send to Y". Simple and predictable, but does not adapt to changes. 🏥 Three static routes in our design:
- Cores and edge router → DMZ (172.16.10.0/24) via the ASA (10.10.101.253).
- ASA → hospital subnets via the HSRP virtual IP (10.10.101.1).
- Edge router → **default route** (0.0.0.0/0) to the ISP.

**Default route (0.0.0.0/0).** 📘 "If no other route matches, send here." Used to reach the Internet.

**Dynamic routing protocol.** 📘 Routers tell each other about networks automatically and adapt when links fail.

**OSPF (Open Shortest Path First).** *What:* an open-standard **link-state** interior routing protocol. *How:*
1. Routers send **Hello** packets (every 10 s on Ethernet; **dead interval** 40 s) to discover **neighbours** on shared links.
2. Neighbours go through states (Down → Init → 2-Way → ExStart → Exchange → Loading → **FULL**).
3. They exchange **LSAs** (Link State Advertisements) so every router has the same map of the network (the LSDB).
4. Each router runs **Dijkstra's Shortest Path First algorithm** on that map to compute the best path, based on **cost** (cost = reference bandwidth / interface bandwidth).
5. On a multi-access network (like a VLAN), a **DR** and **BDR** (Designated Router / Backup) are elected to reduce flooding.
6. Large networks are split into **areas**; area 0 is the backbone.

🏥 The two cores and the edge router run OSPF. Check 6: "All neighbours FULL on VLAN 99 and VLAN 101." Check 7: the edge router has OSPF routes to every department subnet through both cores.

**Passive interface.** 📘 An interface whose network is still **advertised** by OSPF, but which sends **no Hellos**, so no neighbour forms on it. *Why:* there are no routers in a department VLAN, only PCs, so Hellos there are wasted, and they are a security risk (a rogue device could try to form an adjacency). 🏥 Department VLANs are passive. The cores peer only on VLAN 99 and VLAN 101. This fixed problem #3 (OSPF neighbours on some VLANs kept dropping or stayed stuck).

**Administrative distance (AD).** 📘 How much a router trusts a route source; lower wins. Connected 0, static 1, OSPF 110, RIP 120. Useful if asked "what if both a static and an OSPF route exist?" (the static one wins).

**ECMP (Equal-Cost Multi-Path).** 📘 If two paths have the same cost, OSPF installs both and shares traffic. 🏥 The edge router learned department routes "through both cores", which is ECMP.

## 2.5 Redundancy terms

**FHRP (First Hop Redundancy Protocol).** 📘 A family of protocols that make the default gateway redundant. A PC can have only one gateway address configured; FHRP lets two devices share it.

**HSRP (Hot Standby Router Protocol).** *What:* Cisco's FHRP. *How:*
- Two (or more) routers form a **group** and share a **virtual IP** and a **virtual MAC** (`0000.0c07.acXX`, where XX is the group number in hex, for HSRPv1).
- The one with the **highest priority** (default 100) becomes **Active** and answers for the virtual IP. The next becomes **Standby**.
- They exchange **Hello** messages (default every **3 s**; **hold time 10 s**). If the Standby stops hearing the Active for the hold time, it takes over.
- **Preempt** lets a higher-priority router take the Active role back when it returns. Without preempt, the current Active keeps the role.
- Messages are sent to multicast 224.0.0.2 (v1) or 224.0.0.102 (v2), UDP port 1985.

🏥 For every VLAN: SW1 priority **110** = Active; SW2 priority **100** = Standby; **preempt on**. The group number equals the VLAN number (your screenshot shows Grp 10, 20, … 101). Virtual IP = `.1`.

**Analogy:** HSRP is two receptionists sharing one desk phone number. Callers always dial the same number. Normally receptionist A picks up. If A goes on a break, B picks up the same number. Callers never notice.

**VRRP (Virtual Router Redundancy Protocol).** 📘 The open-standard equivalent (RFC 5798). Similar idea; the main router is the "Master", preempt is on by default, and the virtual IP can be a real interface address.

**GLBP (Gateway Load Balancing Protocol).** 📘 Cisco-only. Unlike HSRP/VRRP, **all** routers forward traffic at once (load balancing), using several virtual MACs for one virtual IP.

**Convergence.** 📘 The time a network takes to adjust after a change (e.g. a failure) until traffic flows normally again.

## 2.6 Security terms

**ACL (Access Control List).** *What:* an ordered list of permit/deny rules on a router or Layer 3 switch. *How:* checked **top to bottom**; the **first match** wins; if nothing matches, there is an **implicit "deny any"** at the end. Applied to an interface **in** (as traffic enters) or **out** (as it leaves).
- **Standard ACL** (1-99): matches **source IP only**. Place it close to the destination.
- **Extended ACL** (100-199 or named): matches **source, destination, protocol and ports**. Place it close to the source.
- **Wildcard mask**: the inverse of a subnet mask (0 = must match, 1 = ignore). `10.10.60.0 0.0.0.255` = the whole 10.10.60.0/24.

🏥 Our named ACLs: `ACL-IOT-ISOLATE`, `ACL-WIFI-ISOLATE` (cores), `INSIDE_ACL`, `DMZ_IN` (ASA), `WAN_IN` (edge router).

**Stateless vs stateful filtering.** 📘 A **stateless** filter (a normal router ACL) checks each packet alone; it does not remember that a reply belongs to a request you sent. A **stateful** firewall keeps a **connection table**: when an inside host opens a connection, the firewall remembers it and automatically allows the replies.

**Firewall.** 📘 A device that enforces a security policy between zones. Types: packet filter (stateless ACL), stateful firewall, application/next-generation firewall, cloud firewall. 🏥 The literature (Anwar et al.) guided our use of a **stateful ASA** in Packet Tracer and NSGs in Azure.

**Cisco ASA (Adaptive Security Appliance).** 📘 Cisco's stateful firewall. 🏥 We used an **ASA 5505**, named `Hosp-ASA-FW`.

**Security level (ASA).** 📘 Each ASA interface has a level from 0 (least trusted, e.g. outside) to 100 (most trusted, inside). By default, traffic may flow from a **higher to a lower** level, but not from lower to higher unless an ACL allows it. 🏥 **inside = 100**, **DMZ = 50**.

**Inspection (ASA).** 📘 The ASA's stateful engine for specific protocols. By default the ASA does **not** track ICMP statefully, so ping replies coming back are dropped. `inspect icmp` fixes that. 🏥 We enabled ICMP inspection "so that ping replies are allowed back" (fix #6).

**DMZ (Demilitarized Zone).** *What:* a separate network zone for servers that the public must reach (web, email). *Why:* if the public server is hacked, the attacker is still outside the internal network. 🏥 DMZ 172.16.10.0/24, ASA's DMZ interface 172.16.10.1, web portal 172.16.10.10. The rule `DMZ_IN` means the web server may only **reply** to web requests and may not start any connection into the hospital.

**Analogy:** The DMZ is a hospital's reception lobby. The public can walk in and talk to the receptionist, but the lobby has no door into the operating theatres.

**Segmentation / microsegmentation.** 📘 Dividing a network into zones with controlled traffic between them. Microsegmentation goes further, controlling traffic even between workloads in the same tier. 🏥 Azure's Pharmacy→ICU block is a step towards microsegmentation.

**NAT (Network Address Translation).** 📘 Rewrites private source addresses into a public address so private hosts can reach the Internet. ⚠️ Not verified in our Packet Tracer build (see 0.2 #2). 🏥 In Azure, a **NAT Gateway** was used temporarily only so VMs could download packages, then deleted.

**VPN (Virtual Private Network) and IPsec.** 📘 A VPN creates an encrypted tunnel over a public network. **IPsec** is the protocol suite used for site-to-site VPNs (IKE for key exchange; ESP for encryption). 🏥 Our Packet Tracer cloud link is a **simulated** VPN: traffic is routed and filtered, but **not encrypted**; no IPsec tunnel is configured. Say this honestly.

## 2.7 Service terms

**DHCP (Dynamic Host Configuration Protocol).** 📘 Gives devices their IP address, mask, gateway and DNS automatically. Four steps: **D**iscover, **O**ffer, **R**equest, **A**cknowledge (**DORA**). Uses UDP 67 (server) and 68 (client). Discover is a **broadcast**, so it cannot cross a router by itself.

**DHCP relay / `ip helper-address`.** 📘 A router/SVI command that catches DHCP broadcasts in a VLAN and forwards them as unicast to a DHCP server in another subnet. It also fills in the `giaddr` field so the server knows which pool (subnet) to use. 🏥 One DHCP server (10.10.99.11) serves every VLAN; the core SVIs forward requests to it with a helper address. Check 8: PC-ICU got 10.10.20.10, gateway 10.10.20.1, DNS 10.10.99.11.

**DNS (Domain Name System).** 📘 Translates names (e.g. `example.com`) into IP addresses. UDP/TCP port 53. 🏥 The same server, 10.10.99.11, is the DNS server in Packet Tracer. In Azure, DNS is provided by the platform at **168.63.129.16**.

**HTTP / HTTPS.** 📘 The web protocols, TCP 80 and 443. 🏥 The DMZ web portal serves HTTP on port 80.

**Syslog.** 📘 A standard for sending log messages from devices to a central server (UDP 514). Severity levels 0 (Emergency) to 7 (Debugging). *Why:* one place to see what happened on every device, which helps troubleshooting and security audits. 🏥 Core switches and the edge router send logs to 10.10.99.12. Only logs from Core-Dist-SW1 and the edge router were observed. The ASA in Packet Tracer does not accept `logging` commands.

**TFTP (Trivial File Transfer Protocol).** 📘 A very simple file transfer protocol (UDP 69). IP phones download their configuration file from a TFTP server at boot.

**DHCP option 150.** 📘 A Cisco DHCP option that tells IP phones the TFTP server address (the call manager). 🏥 "The DHCP pool for phones tells them where the call manager is" (fix #5: "pointed the phones' DHCP option at it").

## 2.8 Voice and QoS terms

**VoIP (Voice over IP).** 📘 Carrying phone calls as IP packets. Signalling sets up the call (Cisco phones use **SCCP/Skinny** with CME); the voice itself travels as **RTP** packets over UDP.

**Cisco CME (Communications Manager Express).** 📘 Call-control software that runs on a Cisco router and registers IP phones, giving them extension numbers. 🏥 The edge router (Hosp-Edge-RTR) runs CME. Two Cisco 7960 phones registered: **1001 (Admin)** and **1002 (ICU)**. Check 9: dialling 1002 from 1001 makes the other phone ring.

**QoS (Quality of Service).** 📘 Treating some traffic better than others when the network is busy. Steps: **classify** (what is it?), **mark** (label it), **queue/schedule** (send important first), **police/shape** (limit rate).

**DSCP (Differentiated Services Code Point).** 📘 A 6-bit field in the IP header (values 0-63) that marks a packet's priority. Common values: **EF = 46** (Expedited Forwarding, used for voice), **AF41 = 34** (video), **CS1 = 8** (low priority / "scavenger"), **0** (best effort).

**Trust boundary / `mls qos trust dscp`.** 📘 Where the network starts believing the DSCP marks set by devices. If a port does not trust marks, the switch resets them to 0. 🏥 QoS is enabled and access and core ports **trust DSCP** set by phones, so voice keeps high priority. Check 11: `show mls qos interface fa0/2` → `trust state: trust dscp`.

**Marking IoT as DSCP 8.** 🏥 Traffic from the IoT switch is marked **DSCP 8 (CS1, low priority)** at the core.

**Policing / rate limiting.** 📘 Dropping or re-marking traffic above a set rate (`police` command). 🏥 Not possible: Packet Tracer does not support the `police` command, so IoT is isolated and marked low priority but **not rate limited**.

## 2.9 Wireless terms

**Wireless Access Point (AP).** 📘 Connects Wi-Fi devices to the wired network. A **standalone/autonomous AP** is configured individually; a **lightweight AP** is controlled by a **WLC (Wireless LAN Controller)**. 🏥 One standalone AP (`Hosp-WiFi-AP`) on the IoT/Wi-Fi switch serves a guest phone and a staff laptop in **VLAN 80**. No WLC was used (the checklist says remove WLC from the slides).

**SSID.** 📘 The Wi-Fi network name. ⚠️ The SSID name and Wi-Fi security (WPA2 etc.) are not stated in your materials.

## 2.10 Azure terms

**Microsoft Azure.** 📘 Microsoft's public cloud. 🏥 We used an **Azure for Students** subscription (limited credit) in the **Central India** region.

**Region / Availability zone.** 📘 A region is a group of data centres in one geographic area. A zone is a separate building within a region. 🏥 VMs ran in Central India, zone 1.

**Resource group.** 📘 A folder that holds related Azure resources; deleting it deletes everything inside. 🏥 `rg-hospital`.

**VNet (Virtual Network).** 📘 Your private network in Azure, with an address space you choose. 🏥 `vnet-hospital`, 10.0.0.0/16.

**Subnet (Azure).** 📘 A range inside the VNet. 📘 Azure **reserves 5 addresses** in every subnet: `.0` (network), `.1` (default gateway), `.2` and `.3` (Azure DNS mapping), and the last (broadcast). So a /24 has 251 usable addresses. 🏥 12 subnets: 10 departments + 2 reserved firewall subnets.

**System routes.** 📘 Routes Azure creates automatically so all subnets in a VNet can reach each other and (if allowed) the Internet. You do not configure routing between subnets. 🏥 This replaces OSPF and the core switches.

**Private subnet / default outbound access.** 📘 Older Azure VMs could reach the Internet without any configuration ("default outbound access"). A **private subnet** turns this off, so a VM reaches the Internet only through an explicit path (NAT gateway, load balancer or public IP). 🏥 The 10 department subnets were created as private subnets.

**NIC (Network Interface Card).** 📘 In Azure, a virtual network card resource. Each NIC belongs to one subnet. A VM can have several NICs, and a NIC can have several IP configurations. 🏥 Each VM has two NICs in different subnets; `nic-ehr` has two IPs (EHR .10 and PACS .11).

**NSG (Network Security Group).** *What:* Azure's built-in stateful packet filter. A list of rules attached to a subnet and/or a NIC. *How:*
- Each rule has: **priority** (100-4096, lower is checked first), name, **source**, **source port**, **destination**, **destination port**, **protocol**, **direction** (inbound/outbound), **action** (allow/deny). These five match fields are the "5-tuple".
- The first matching rule wins; processing stops.
- **Stateful:** if a flow is allowed in one direction, the reply is allowed automatically.
- **Default rules** (priority 65000+), which you cannot delete but can override: inbound `AllowVnetInBound` (65000), `AllowAzureLoadBalancerInBound` (65001), `DenyAllInBound` (65500); outbound `AllowVnetOutBound` (65000), `AllowInternetOutBound` (65001), `DenyAllOutBound` (65500).
- For traffic between two subnets, **both** NSGs are checked: the **source subnet's outbound** rules and the **destination subnet's inbound** rules. Both must allow it.

🏥 10 NSGs (nsg-admin, nsg-icu, nsg-opd, nsg-radlab, nsg-pharmacy, nsg-iot, nsg-staff, nsg-guest, nsg-servers, nsg-dmz), **21 policy rules**. Every NSG has `Allow-Bastion-SSH` (100) and `Deny-All-In` (4000).

**Service tag.** 📘 A named group of Azure addresses, e.g. `VirtualNetwork`, `Internet`, `AzureLoadBalancer`, used in NSG rules instead of IP ranges.

**168.63.129.16.** 📘 A special Azure platform address used for DNS, DHCP, health probes and VM agent communication. 🏥 It appears as "Azure DNS" in the replay page, and the Azure PDF says the Bastion rule allows SSH from it.

**Azure Bastion.** 📘 A managed service that lets you SSH/RDP into VMs **from the browser** over their private IPs, so the VMs need **no public IP**. 🏥 We used the **Developer tier** (free; one session at a time; no file transfer).

**Network Watcher.** 📘 Azure's network diagnostics service. **IP flow verify** is one of its tools: you give it a VM, NIC, direction, protocol, local and remote IP/port, and it tells you whether the flow is **allowed or denied** and **names the NSG rule** responsible. 🏥 Run for all 7 tests. It only works on **running** VMs.

**NAT Gateway.** 📘 Gives private subnets outbound Internet access through a public IP. 🏥 `natgw-setup` with `pip-natgw` was attached temporarily for software installs, along with a temporary rule `TEMP-Setup-Web-Out` (priority 150); both were removed and the gateway deleted afterwards.

**Azure Load Balancer.** 📘 Distributes incoming traffic across several VMs and health-checks them. 🏥 Planned for the DMZ web portal (Tier 2) but not built. `Allow-LB-Probe` exists on nsg-dmz, ready for it.

**Azure Firewall.** 📘 Microsoft's managed stateful firewall with central logging and FQDN (domain name) filtering. 🏥 Planned as "Tier 3", **dropped because of cost (about $9-10 a day)**. Its two subnets (`AzureFirewallSubnet` 10.0.0.0/26, `AzureFirewallManagementSubnet` 10.0.0.64/26) exist but are empty.

**vCPU quota / SKU.** 📘 Azure limits how many virtual CPUs a subscription can use per region. A **SKU** is a specific product size (e.g. `Standard_B2ats_v2`). `SkuNotAvailable` means that size has no capacity in that region/zone. 🏥 Quota = 6 regional vCPUs; B1s/B1ms/A1_v2 not available; only `Standard_B2ats_v2` (2 vCPUs) worked → exactly **3 VMs**.

**Azure CLI / Cloud Shell.** 📘 Command-line tool for Azure (`az ...`), and a browser-based shell that has it pre-installed. 🏥 The network was built on 9 November 2026 using Azure CLI commands in Cloud Shell (Bash). `az vm run-command` ran commands inside VMs.

**Auto-shutdown / deallocate.** 📘 Stopping a VM so you stop paying for compute. 🏥 Auto-shutdown at 17:30 UTC (11 PM IST) on every VM.

## 2.11 Testing and Linux tool terms

**netcat (`nc`).** 📘 A simple tool to open TCP/UDP connections or listen on a port. `nc -lk <port>` = listen and keep listening; `nc -z -w5 <ip> <port>` = just test whether the port connects (`-z`), give up after 5 seconds (`-w5`). `nc -s <ip>` = use this source address. 🏥 Used both for the "hospital services" (listeners on vm-ehr) and for the tests.

**systemd service.** 📘 A Linux background service that starts at boot. 🏥 The three `nc` listeners and the `srcroute` policy-routing fix run as systemd services.

**tcpdump.** 📘 Command-line packet capture tool. Saves packets to a **.pcap** file.

**tshark.** 📘 The command-line version of Wireshark. 🏥 Used to convert each pcap into a CSV with the fields `frame.time_relative, ip.src, ip.dst, protocol, info`.

**Wireshark.** 📘 A graphical packet analyser. 🏥 The pcaps were opened in Wireshark on a laptop.

**pcap.** 📘 The standard file format for captured packets.

**TCP three-way handshake.** 📘 How TCP opens a connection: client sends **SYN**; server answers **SYN-ACK**; client sends **ACK**. Closing uses **FIN** and **ACK**. If the client hears nothing after a SYN, it **retransmits** the SYN a few times, then gives up (timeout). 🏥 Allowed tests show a full handshake + clean FIN close; blocked tests show only repeated SYNs and no reply.

**Silent drop vs reject.** 📘 A firewall can **drop** (discard silently; sender waits and times out) or **reject** (send back a TCP RST or ICMP unreachable; sender fails instantly). 🏥 NSGs drop silently, which is why blocked tests "Timed out".

**Policy-based (source) routing, `ip rule`.** 📘 Linux can choose a routing table based on the **source address** of a packet. 🏥 On vm-a and vm-iot, the `srcroute` service adds `ip rule from 10.0.8.10 lookup 200` (and `from 10.0.5.10 lookup 200`) so traffic sourced from the second NIC's IP leaves through the second NIC. Without it, Azure drops the packets as **spoofed** (an IP that does not belong to the NIC it left from).

**Dry run.** 🏥 Running each test once just to see the result (`nc -z -w5`, printing CONNECTED or BLOCKED) before the recorded capture run.

## 2.12 Tool terms

**Cisco Packet Tracer.** 📘 Cisco's free network simulator. You drag devices, cable them, and configure them with the real Cisco IOS command line. It has **Realtime mode** (things happen live) and **Simulation mode** (step through packets one by one and watch them move). It supports a subset of real IOS features.

**`packet-replay.html`.** 🏥 A single self-contained web page we built that replays the seven real Azure captures as an animation, in the style of Packet Tracer's simulation mode. Allowed packets teal; blocked packets red and stopping at the NSG that denied them. Built by a Python script `build.py` that embeds the CSVs into an HTML template.


---

# 3. Project Breakdown

## 3.1 Title, aim and objectives

🏥 **Title (report):** *Design and Implementation of a Secure Smart Hospital Network using Cisco Packet Tracer and Microsoft Azure.*

**Aim in one line:** design a hospital network that is **segmented, secure and redundant**, build it twice (Packet Tracer and Azure), and **prove with tests** that it behaves that way.

**Objectives (from the report):**
1. Build a hospital network in Cisco Packet Tracer with one VLAN per department, redundancy, a firewall with a DMZ, voice and Wi-Fi.
2. Rebuild the same design in Microsoft Azure, where each department is a subnet and each firewall rule is an NSG rule.
3. Test every allowed path, every blocked path and every failover case, and record the results.

**Azure aim as set by the teacher (Azure PDF):** move the Packet Tracer design to Azure **with no on-premises side, no VPN and no cloud backup link**. Deliverables: a segmented secure Azure network, real evidence (packet captures + IP flow verify), an animated packet-flow page, and a live demo.

## 3.2 Methodology (five steps, used for both builds)

🏥 Figure 1 of the report:

1. **List departments and needs.**
2. **Write the security policy** (who may talk to whom).
3. **Build the network.**
4. **Test** allowed paths, blocked paths and failover.
5. **Fix and test again**, repeating steps 3-5 until every test passes.

**Why this order?** Writing the policy *before* building means you have a clear "expected result" for every test. Without a written policy you cannot say whether a ping succeeding is good or bad.

**Departments:** Administration, ICU, Outpatients (OPD), Radiology and Lab, Pharmacy. Plus medical IoT devices, IP phones, Wi-Fi users, a server room and a public web portal.

## 3.3 Literature survey (14 papers) and what each gave us

| Group | Papers | Lesson we took |
|---|---|---|
| Hospital/enterprise networks in Packet Tracer | Kumar 2023 (cloud-linked healthcare network, QoS, load balancing); Jassim 2024 (Medicine City hospital, VLAN and subnet planning); Ghosh 2025 **MediNet** (VLANs, ACLs, NAT, VoIP, DMZ, OSPF, STP, simulated cloud; closest to ours); Mughaid 2026 (IoT smart hospital, HSRP vs VRRP vs GLBP, penetration testing); Liu 2025 (three-layer SME network with VLAN+OSPF+HSRP+ACL+NAT+IPsec; **HSRP failover under 6 s when core switch powered off**); Siddique 2011 (private addressing, subnet per floor, L3 switches, secure WLAN); Sebagabo 2025 (inter-VLAN routing in an emergency department) | Plan one subnet per department first; use VLAN+OSPF+HSRP+ACL; **test** the design, including failover (our failover test follows Liu's method) |
| IoT in smart hospitals | Uslu 2020; Yadegari & Asosheh 2025 (security in every layer); AbdulGhaffar 2020 and Al-Joboury 2018 (IoT patient monitoring in Packet Tracer); Sallabi 2025 (management and monitoring review) | IoT is useful but the weakest device, so **isolate it** |
| Security and cloud | Anwar 2021 (firewall types and placement); Gao 2022 (hospital moving to cloud, security before vs after) | Stateful firewall + DMZ; rules must be **rethought** for the cloud |

**Research gap we fill (slide 5):**
1. **Simulation only:** most papers stop at Packet Tracer → we also built on a **real cloud**.
2. **Only "it works" tests:** they rarely test what should be blocked → we tested **blocked paths**.
3. **Failover not tested:** redundancy is configured but rarely broken on purpose → we **switched devices off and measured**.

How MediNet differs from ours (likely question): MediNet is the closest design, but (a) we tested failover step by step, and (b) we rebuilt the design on a real cloud platform instead of only simulating one.

## 3.4 Part A: Packet Tracer build, component by component

### 3.4.1 Topology (collapsed core)

```
                         [Simulated Azure site 192.168.10.0/24]
                          Azure-EHR-Backup  Azure-Monitor-VM
                                   \        /
                                 Azure-VNet-SW (2960)
                                        |
 Hosp-Edge-RTR (2911) ---- ISP-Router (2911) ---- Azure-VPN-GW (2911)
   CME, WAN_IN ACL            203.0.113.1
   10.10.101.254 (VLAN 101 side)
        |
 Hosp-ASA-FW (ASA 5505) --- DMZ-SW (2960) --- Hosp-Web-Portal 172.16.10.10
   inside 10.10.101.253        (DMZ side 172.16.10.1)
     /            \
Core-Dist-SW1 ==Po1 (LACP, 2 cables)== Core-Dist-SW2      Server-Farm-SW (2960, VLAN 99)
 3560, HSRP Active 110                3560, HSRP Standby 100     EHR-DB 10.10.99.10
     |  \  \  \  \  \                      / / / / / |            DHCP-DNS 10.10.99.11
     (solid = forwarding uplink, dashed = STP-blocked backup)     PACS-Syslog 10.10.99.12
     |
 SW-Admin(10) SW-ICU(20) SW-OPD(30) SW-Rad-Lab(40) SW-Pharmacy(50) SW-IoT-WiFi(60,80)
   PCs,printer  PCs,laptop  PCs,printer PCs,printer   PCs,printer   Patient monitor,
   Phone 1001   Phone 1002                                          temperature sensor,
                                                                    Wi-Fi AP: guest phone,
                                                                    staff laptop
```

(Phones use voice VLAN 70.)

### 3.4.2 Devices table (from the report, plus items seen in screenshots)

| Device | Model | Job |
|---|---|---|
| Core-Dist-SW1, Core-Dist-SW2 | Cisco **3560** (Layer 3) | Route between VLANs (SVIs), run HSRP and OSPF |
| SW-Admin, SW-ICU, SW-OPD, SW-Rad-Lab, SW-Pharmacy, SW-IoT-WiFi | Cisco **2960** | One access switch per department |
| Server-Farm-SW | Cisco 2960 | Connects the three servers |
| Hosp-ASA-FW | Cisco **ASA 5505** | Firewall with inside and DMZ zones |
| Hosp-Edge-RTR | Cisco **2911** | Edge router to the ISP; also the call manager (CME) |
| ISP-Router, Azure-VPN-GW | Cisco 2911 (both, per screenshot) | Stand-ins for the Internet and the cloud gateway |
| EHR-DB-Srv, DHCP-DNS-Srv, PACS-Syslog-Srv | Server-PT | Records; DHCP+DNS; imaging + Syslog |
| Hosp-Web-Portal | Server-PT | Public web site in the DMZ |
| Azure-EHR-Backup, Azure-Monitor-VM | Server-PT | Simulated cloud servers |
| DMZ-SW, Azure-VNet-SW | 2960 (⚠️ screenshot only, not in report table) | Connect the DMZ server and the two cloud servers |
| End devices | PCs, laptops, printers, 2 IP phones (7960), patient monitor, temperature sensor, Wi-Fi AP, guest smartphone, staff laptop | Users in each department |

### 3.4.3 VLAN and IP plan

| VLAN | Use | Subnet | Gateway (HSRP VIP) | SW1 | SW2 |
|---|---|---|---|---|---|
| 10 | Administration | 10.10.10.0/24 | 10.10.10.1 | .2 | .3 |
| 20 | ICU | 10.10.20.0/24 | 10.10.20.1 | .2 | .3 |
| 30 | OPD | 10.10.30.0/24 | 10.10.30.1 | .2 | .3 |
| 40 | Radiology and Lab | 10.10.40.0/24 | 10.10.40.1 | .2 | .3 |
| 50 | Pharmacy | 10.10.50.0/24 | 10.10.50.1 | .2 | .3 |
| 60 | Medical IoT | 10.10.60.0/24 | 10.10.60.1 | .2 | .3 |
| 70 | VoIP (voice VLAN) | 10.10.70.0/24 | 10.10.70.1 | .2 | .3 |
| 80 | Wi-Fi (guest + staff) | 10.10.80.0/24 | 10.10.80.1 | .2 | .3 |
| 99 | Server farm | 10.10.99.0/24 | 10.10.99.1 | .2 | .3 |
| 101 | Firewall inside link | 10.10.101.0/24 | 10.10.101.1 | .2 | .3 (⚠️ assumed by the pattern) |
| – | DMZ (on ASA) | 172.16.10.0/24 | 172.16.10.1 | | |
| – | Link to ISP | 203.0.113.0/30 | – | | |
| – | Simulated Azure site | 192.168.10.0/24 | – | | |

Other fixed addresses: ASA inside 10.10.101.253, edge router 10.10.101.254, ISP router 203.0.113.1, web portal 172.16.10.10, simulated cloud servers 192.168.10.10 and 192.168.10.20.

**The pattern:** the VLAN number is the third octet (VLAN 20 → 10.10**.20**.0). `.1` = virtual gateway, `.2` = SW1, `.3` = SW2. This makes troubleshooting easy: seeing 10.10.50.x, you instantly know it is Pharmacy.

### 3.4.4 Features, grouped (everything that was implemented)

| Group | Feature | Purpose |
|---|---|---|
| Switching | VLANs + 802.1Q trunks | Separate departments; carry all VLANs on uplinks |
| | PVST+ | Two uplinks per access switch without loops |
| | EtherChannel (LACP), Po1 | Two core-to-core cables as one; survives one cable failure |
| Routing | Inter-VLAN routing via SVIs | Routing between departments at the core |
| | OSPF | Cores and edge router share routes automatically; neighbours only on VLAN 99 and 101; department VLANs passive |
| | Static routes | Cores + edge → DMZ via ASA; ASA → hospital via HSRP VIP; edge → default route to ISP |
| Redundancy | HSRP with preempt | Shared virtual gateway `.1` for every VLAN; SW1 110 Active, SW2 100 Standby |
| Services | DHCP (one server, helper address) | Automatic addressing for all VLANs |
| | DNS (same server) | Name resolution |
| | HTTP (DMZ) | Public web portal |
| | Syslog | Central logs from cores and edge router |
| Voice | CME on edge router | Phones register: 1001 Admin, 1002 ICU |
| | Voice VLAN 70 | Phone and PC share one port, separate VLANs |
| | TFTP + DHCP option | Phones find the call manager and download settings |
| QoS | DSCP trust | Keep phones' priority marks across the network |
| | DSCP marking (IoT → 8) | IoT traffic marked low priority at the core |
| Wireless | Standalone AP, VLAN 80 | Guest phone and staff laptop |
| Cloud | Simulated Azure site via ISP router | Clinical PCs and EHR reach cloud backup/monitor servers (routed and filtered, not encrypted) |
| Security | ACL-IOT-ISOLATE (cores, VLAN 60) | IoT may use DHCP/DNS and reach Internet/cloud; not hospital subnets |
| | ACL-WIFI-ISOLATE (cores, VLAN 80) | Same for Wi-Fi |
| | ASA INSIDE_ACL | Hospital users may open the DMZ portal on port 80 and use ping (⚠️ see 0.2 #1) |
| | ASA DMZ_IN | Web server may only reply to web requests; cannot start connections inward |
| | Edge WAN_IN | Only the simulated Azure subnet and replies to hospital traffic may enter |
| | ASA security levels + ICMP inspection | inside 100, DMZ 50; ping replies allowed back |

### 3.4.5 Packet Tracer security policy

| From | To | Decision |
|---|---|---|
| Department PCs | EHR, DHCP-DNS and PACS servers | Allowed |
| Department PCs | Other department PCs | Allowed |
| Department PCs and EHR server | Simulated Azure servers | Allowed |
| Department PCs | DMZ web portal (HTTP) | Allowed |
| IoT and Wi-Fi devices | Internet and simulated Azure | Allowed |
| IoT devices | Department PCs and servers | **Blocked** |
| Wi-Fi devices (guest and staff) | Department PCs and servers | **Blocked** |
| DMZ web portal | Any hospital subnet | **Blocked** |
| Internet (ISP router) | Any hospital subnet | **Blocked** |

## 3.5 Part B: Azure build, component by component

### 3.5.1 Network

- One VNet `vnet-hospital` **10.0.0.0/16**, resource group `rg-hospital`, region **Central India**.
- **12 subnets**:

| Subnet | Range | Purpose | What is placed there |
|---|---|---|---|
| snet-admin | 10.0.1.0/24 | Administration | none (subnet + NSG only) |
| snet-icu | 10.0.2.0/24 | ICU | 10.0.2.10 (vm-a, eth0) |
| snet-opd | 10.0.3.0/24 | Outpatients | none |
| snet-radlab | 10.0.4.0/24 | Radiology and Lab | none (spare NIC 10.0.4.10 not attached) |
| snet-pharmacy | 10.0.5.0/24 | Pharmacy | 10.0.5.10 (vm-iot, eth1) |
| snet-iot | 10.0.6.0/24 | Medical IoT | 10.0.6.10 (vm-iot, eth0) |
| snet-staff | 10.0.7.0/24 | Staff Wi-Fi | none |
| snet-guest | 10.0.8.0/24 | Guest Wi-Fi | 10.0.8.10 (vm-a, eth1) |
| snet-servers | 10.0.10.0/24 | EHR and PACS | 10.0.10.10 EHR, 10.0.10.11 PACS (vm-ehr) |
| snet-dmz | 10.0.20.0/24 | Public web portal | none (spare NIC 10.0.20.10) |
| AzureFirewallSubnet | 10.0.0.0/26 | Reserved for Azure Firewall | empty |
| AzureFirewallManagementSubnet | 10.0.0.64/26 | Reserved for Azure Firewall Basic | empty |

Note the pattern again: third octet = department number (1 Admin, 2 ICU, … 10 Servers, 20 DMZ), similar to the VLAN numbers in Packet Tracer.

### 3.5.2 Virtual machines: 3 VMs, 6 roles

| VM | Size | NIC | Private IP | Role |
|---|---|---|---|---|
| vm-ehr | Standard_B2ats_v2 | nic-ehr | 10.0.10.10 | EHR records server (ports 1433, 1883) |
| vm-ehr | | nic-ehr, second IP (ipconfig-pacs) | 10.0.10.11 | PACS imaging server (11112) |
| vm-a | Standard_B2ats_v2 | nic-icu (eth0) | 10.0.2.10 | ICU computer |
| vm-a | | nic-guest (eth1) | 10.0.8.10 | Guest Wi-Fi device |
| vm-iot | Standard_B2ats_v2 | nic-iot (eth0) | 10.0.6.10 | IoT medical sensor |
| vm-iot | | nic-pharmacy (eth1) | 10.0.5.10 | Pharmacy computer |

All: Ubuntu 22.04, Standard HDD, **no public IP**, user `azureuser` with password login, auto-shutdown 17:30 UTC.

**Why only 3 VMs?** The student subscription allows **6 regional vCPUs**. The small sizes (B1s, B1ms, A1_v2) gave `SkuNotAvailable` in Central India, and B1s had no capacity in the other allowed regions (Austria East, Korea Central, Malaysia West, Southeast Asia) either. Only `Standard_B2ats_v2` (2 vCPUs) worked → 6 ÷ 2 = **3 VMs**. The original plan was 12 VMs, and even a 6-VM fallback did not fit.

**Why is the 2-NIC trick still a fair test?** Each NIC sits in its own subnet, and NSG rules are applied per subnet. Traffic from `nic-guest` is checked by `nsg-guest` exactly as if it came from a separate guest computer.

### 3.5.3 Services and tools on the VMs

- On vm-ehr, three systemd services run `nc -lk` listeners: 10.0.10.10:**1433** (EHR DB), 10.0.10.10:**1883** (MQTT), 10.0.10.11:**11112** (PACS). They are **not** real SQL/MQTT/DICOM software; they only prove the network lets a connection through.
- `netcat-openbsd`, `tcpdump`, `tshark` installed on all three VMs via `az vm run-command`.
- Source-routing fix (`srcroute` service) on vm-a and vm-iot for the second NIC.
- **Temporary Internet for installs:** NAT Gateway `natgw-setup` + public IP `pip-natgw`, and temporary rule `TEMP-Setup-Web-Out` (priority 150) on nsg-iot and nsg-servers. All removed after installation.
- **Azure Bastion (Developer tier)** for browser SSH. First login failed (mistyped password); passwords were reset on all VMs with `az vm user update`.

### 3.5.4 Azure security policy (default deny)

| From | To | Port | Decision | NSG / rule |
|---|---|---|---|---|
| Admin, ICU, OPD, Rad-Lab, Pharmacy, DMZ | EHR 10.0.10.10 | TCP 1433 | Allowed | nsg-servers / Allow-EHR-SQL |
| ICU, OPD, Rad-Lab | PACS 10.0.10.11 | TCP 11112 | Allowed | nsg-servers / Allow-PACS-DICOM |
| IoT | EHR 10.0.10.10 | TCP 1883 | Allowed | nsg-servers / Allow-IoT-MQTT (+ nsg-iot / Allow-MQTT-EHR-Out) |
| IoT | Internet or anything else | any | Blocked | nsg-iot / Deny-Internet-Out, Deny-All-Out |
| Guest | Any hospital address 10.0.0.0/16 | any | Blocked | nsg-guest / Deny-Hospital-Out (+ nsg-servers / Deny-Guest-In) |
| Guest | Internet | TCP 80, 443 | Allowed | nsg-guest / Allow-Web-Out |
| Staff | DMZ portal and Internet | TCP 80, 443 | Allowed | nsg-staff / Allow-Portal-Out, Allow-Web-Out |
| Staff | Rest of the hospital | any | Blocked | nsg-staff / Deny-Hospital-Out |
| Internet, Staff | DMZ | TCP 80, 443 | Allowed | nsg-dmz / Allow-Web-Internet, Allow-Web-Staff |
| DMZ | EHR only | TCP 1433 | Allowed; rest blocked | nsg-dmz / Allow-EHR-Out, Deny-Hospital-Out |
| Pharmacy | ICU | any | Blocked | nsg-icu / Deny-Pharmacy-In |
| Servers | Internet | any | Blocked | nsg-servers / Deny-Internet-Out |
| Azure Bastion | All VMs | TCP 22 | Allowed | Allow-Bastion-SSH (every NSG) |
| Anything else | Any department | any | Blocked | Deny-All-In (every NSG) |

**Rule counts (verified after setup):** nsg-servers 7, nsg-icu 3, nsg-iot 5, nsg-guest 5, nsg-staff 6, nsg-dmz 7; the other four (admin, opd, radlab, pharmacy) hold only the 2 shared rules (4 × 2 = 8). Total 7+3+5+5+6+7+8 = **41 rules in all**, of which the report calls **21 "policy rules"** (41 − 20 shared rules = 21). That is how "21" is counted. (This arithmetic is mine; it matches both numbers in your materials.)

Other NSG details from the Azure PDF:
- `Allow-LB-Probe` on nsg-dmz (Azure Load Balancer health probe, ready for the planned portal).
- Port 80 as well as 443 is allowed to the DMZ because plain nginx serves port 80.
- Explicit deny rules (Deny-Pharmacy-In, Deny-Guest-In, Deny-Internet-Out) **overlap** with deny-all; they were added so IP flow verify names a specific, meaningful rule as evidence.

### 3.5.5 Packet replay page

- Single self-contained HTML page replaying the 7 real captures.
- Hosts placed by IP (10.0.2.x = ICU, 10.0.10.x = Servers…); 2-NIC VMs shown with both roles.
- Empty subnets (Admin, OPD, Rad-Lab, Staff) greyed out and dashed.
- Each CSV row becomes a packet moving from source to destination in time order. Teal = allowed; red = blocked, stops at the NSG (test 4 stops at nsg-guest on the way out; test 5 crosses the VNet and stops at nsg-icu on the way in). Test 7's DNS lookups to 127.0.0.53 shown grey ("never leaves the VM").
- The page checks every capture against the policy: tick when an allowed test got a reply or a blocked test got none. All 7 pass.
- Controls: scenario selector, Play/Step/Reset, speed 0.25×-4×, one-at-a-time vs real timing, current-packet panel, packet log, "Load capture CSV(s)" (drag and drop, test1.csv-test7.csv), "Download annotated CSV", light/dark theme.
- Made with `build.py` (embeds CSVs into a template). `make_samples.py` generates **practice** CSVs, kept in `sample-csv/` and **marked as invented**.
- It is a **replay of recorded traffic, not a live feed**, and shows source, NSG and destination only, not every internal Azure hop.

## 3.6 Tools and technologies summary

| Category | Item |
|---|---|
| Simulator | Cisco Packet Tracer (Realtime and Simulation modes) |
| Cisco devices | 3560 L3 switches, 2960 access switches, ASA 5505, 2911 routers, 7960 IP phones, AccessPoint-PT |
| Cloud | Microsoft Azure: VNet, subnets, NSGs, NICs, Ubuntu 22.04 VMs, Bastion (Developer), Network Watcher (IP flow verify), NAT Gateway (temporary), Azure CLI + Cloud Shell |
| Linux tools | netcat (`nc`), tcpdump, tshark, systemd, `ip rule` policy routing |
| Analysis | Wireshark, CSV exports |
| Visualisation | `packet-replay.html` built with Python (`build.py`) |
| Report | LaTeX on Overleaf (TikZ diagrams) |

## 3.7 "Algorithms" in this project

Faculty sometimes ask "which algorithm did you use?" for a networking project. These are the real algorithms running inside your design:

| Algorithm | Where | What it computes |
|---|---|---|
| **Dijkstra's Shortest Path First** | OSPF on cores and edge router | Lowest-cost path to every subnet |
| **Spanning Tree Algorithm** (root bridge election + lowest path cost) | PVST+ on all switches | Which ports forward and which block, per VLAN |
| **HSRP election** (highest priority, then highest IP) | Core switches | Which switch is the Active gateway |
| **LACP negotiation** | Po1 between cores | Which links join the bundle |
| **EtherChannel load-balancing hash** (📘 e.g. by source/destination MAC or IP) | Po1 | Which member link each flow uses |
| **First-match rule evaluation** | ACLs (top-down) and NSGs (by priority number) | Permit or deny for each packet/flow |
| **Stateful connection tracking** | ASA and NSGs | Allow replies to established flows |
| **TCP retransmission with back-off** | Linux on the test VMs | When to resend an unanswered SYN |
| **DHCP DORA + relay** | DHCP server and SVIs | Address assignment across subnets |

---

# 4. Working Principle

This section walks through how the whole system works, step by step, as packets actually flow.

## 4.1 Packet Tracer: what happens when the network starts

1. **Links come up.** Switch ports connect.
2. **Spanning Tree runs (PVST+).** Switches exchange BPDUs, elect a root bridge per VLAN, and each access switch keeps one uplink forwarding and blocks the other (orange light).
3. **EtherChannel forms.** LACP negotiates the two core-to-core links into Po1.
4. **SVIs come up** on both cores (one per VLAN).
5. **HSRP elects.** For each VLAN group, SW1 (110) becomes Active and SW2 (100) becomes Standby. SW1 now answers ARP for `.1` with the virtual MAC.
6. **OSPF forms neighbours** on VLAN 99 and VLAN 101 (all FULL), and exchanges routes. The edge router learns all department subnets through both cores.
7. **End devices get addresses.** Each PC broadcasts DHCP Discover → the core SVI's helper address relays it to 10.10.99.11 → the server picks the pool matching the VLAN → PC receives IP, mask, gateway (`.1`) and DNS (10.10.99.11).
8. **Phones boot.** They get an address in VLAN 70, learn the call manager/TFTP address from DHCP, download settings, and register with CME as 1001 and 1002.

## 4.2 Flow 1: Doctor in ICU opens a patient record (allowed)

PC-ICU (10.10.20.10) → EHR (10.10.99.10).

1. Destination is outside 10.10.20.0/24 → send to gateway 10.10.20.1.
2. ARP for 10.10.20.1 → SW1 (Active) replies with the HSRP virtual MAC.
3. Frame goes up SW-ICU's forwarding uplink (Gig0/1) on the trunk, tagged VLAN 20.
4. SW1 routes from SVI Vlan20 to SVI Vlan99 (no ACL on VLAN 20 blocks this).
5. TTL 128 → 127. Delivered via Server-Farm-SW to EHR.
6. Reply returns via 10.10.99.1 (also SW1). Result: replies with TTL=127 (test 12).

## 4.3 Flow 2: Patient monitor tries to reach the EHR (blocked)

IoT device (10.10.60.x) → 10.10.99.10.

1. Packet goes to gateway 10.10.60.1 on the core.
2. As it enters SVI Vlan60, `ACL-IOT-ISOLATE` checks it. Destination is a hospital subnet → **deny**.
3. Result: "Unreachable" (test 17). 📘 (A router that drops a packet because of an ACL usually sends back an ICMP "administratively prohibited" unreachable, which is why a PC shows "Destination host unreachable" rather than a plain timeout.)

But the same IoT device pinging 203.0.113.1 (the ISP/"Internet") is **allowed** (test 16), because the ACL permits non-hospital destinations.

## 4.4 Flow 3: Admin opens the hospital web portal in the DMZ (allowed, HTTP only)

PC-Admin → http://172.16.10.10.

1. To gateway 10.10.10.1 (SW1).
2. SW1's routing table has a **static route**: 172.16.10.0/24 via **10.10.101.253** (ASA inside). Sent out VLAN 101.
3. ASA receives it on **inside** (security level 100). `INSIDE_ACL` permits TCP 80 to the portal. The ASA creates a **connection entry** (stateful).
4. ASA forwards out the **DMZ** interface (172.16.10.1, level 50) → DMZ-SW → web portal.
5. Web portal replies to the PC. The reply enters the ASA on the DMZ side. It matches the existing connection, so it is allowed back (DMZ_IN also permits only replies to web requests).
6. ASA needs a route back to 10.10.10.0/24 → its static route to the hospital subnets via **10.10.101.1 (HSRP VIP)**. Page loads (test 15).

**Why the return route must use the VIP (fix #11):** originally the ASA pointed at SW1's own address (10.10.101.2). When SW1 died, the ASA kept sending replies to a dead address, so the DMZ broke during failover. Pointing at 10.10.101.1 means whichever core is Active receives them.

## 4.5 Flow 4: Web portal tries to reach the EHR (blocked)

Hosp-Web-Portal → 10.10.99.10. The packet enters the ASA from the DMZ (level 50) going to inside (level 100). Lower to higher is not allowed by default, and `DMZ_IN` explicitly allows only replies to web requests. **Dropped** (test 19). This means a hacked web server still cannot reach patient records.

## 4.6 Flow 5: Internet tries to reach the hospital (blocked)

ISP-Router → 10.10.99.10 (ping and telnet to port 80). Packet arrives at the edge router's WAN interface. `WAN_IN` allows only traffic from the simulated Azure subnet and replies to hospital-initiated traffic. A new connection from the Internet matches neither → **dropped** (test 20).

## 4.7 Flow 6: ICU PC reaches the simulated Azure backup (allowed)

PC-ICU → 192.168.10.10. Core routes it toward the edge router (via OSPF/default route), edge router → ISP-Router → Azure-VPN-GW → Azure-VNet-SW → server. On the way back, `WAN_IN` permits it because it comes **from the simulated Azure subnet**. Test 14 passed for 192.168.10.10 and .20. This is a "simulated VPN": routed and filtered, **not encrypted**.

## 4.8 Flow 7: A phone call from Admin to ICU

1. Phone 1001 (VLAN 70) dials 1002.
2. Call signalling goes to CME on the edge router, which knows 1002 is registered and rings it.
3. Voice packets then flow between the phones. Phones mark them with a high DSCP value; access and core ports **trust** that marking, so the priority is kept end to end.
4. Result: the other phone rings (check 9).

## 4.9 Failover sequence 1: uplink failure (test 21)

Shut Gig0/1 on SW-ICU while `ping -t 10.10.99.10` runs from PC-ICU.

1. Gig0/1 goes down; MAC entries learned on it are flushed.
2. Spanning Tree sees that the root path is gone and moves Gig0/2 from blocking to forwarding.
3. During this transition, frames are not forwarded → **about 5 pings lost**.
4. Traffic continues through Gig0/2.

## 4.10 Failover sequence 2: one EtherChannel cable fails (test 22)

Shut Gig0/1 on Core-Dist-SW1. Po1 has two members; one goes down `(D)` and the other stays bundled `(P)`. The logical link `Po1(SU)` stays up. STP and OSPF see **no change** because the logical interface never went down. No outage.

## 4.11 Failover sequence 3: whole core switch fails (test 23), the key demo

Shut **all ports** on Core-Dist-SW1 during `ping -t`.

1. SW2 stops hearing HSRP Hellos from SW1. After the hold time, SW2 becomes **Active** for all 10 VLAN groups (your screenshot: every VLAN shows `Active local`, priority 100).
2. SW2 sends **gratuitous ARP** so switches learn that the virtual MAC now lives towards SW2.
3. Spanning Tree on each access switch unblocks the uplink towards SW2 (because the uplink to SW1 is dead).
4. OSPF on the edge router loses its neighbour SW1 (OSPF adjacency change messages appear in your screenshot) and keeps the routes through SW2.
5. The ASA's return route to the VIP 10.10.101.1 now reaches SW2.
6. Result: **about 5 pings lost**, then replies continue. The simulated Azure site and DMZ portal remain reachable.

**Recovery (test 24):** bring SW1's ports back. Because SW1 has higher priority (110) and **preempt** is on, it takes back the Active role automatically.

## 4.12 Azure: how a flow is decided

For a TCP connection from subnet A to subnet B in the same VNet:

1. The VM sends a SYN. Azure's virtual switch checks **A's NSG outbound** rules (by priority). If a deny matches → dropped silently (example: Guest → EHR, `Deny-Hospital-Out`).
2. Azure system routes deliver it to subnet B (no routers to configure).
3. Azure checks **B's NSG inbound** rules. If an allow matches (example: `Allow-EHR-SQL`) → delivered. If nothing matches before `Deny-All-In` (4000) → dropped.
4. The reply SYN-ACK is allowed automatically because NSGs are **stateful**.

Worked examples:
- **Test 1, ICU → EHR 1433:** nsg-icu outbound: no custom outbound deny, so the default `AllowVnetOutBound` (65000) allows it. nsg-servers inbound: `Allow-EHR-SQL` matches → **Connected**.
- **Test 4, Guest → EHR 1433:** nsg-guest outbound: `Deny-Hospital-Out` matches → **dropped before leaving the subnet**. (Even if it got past, nsg-servers `Deny-Guest-In` would block it.)
- **Test 5, Pharmacy → ICU 22:** nsg-pharmacy outbound allows VNet traffic; nsg-icu inbound: `Allow-Bastion-SSH` (100) is checked first but does not match, because its source is Bastion, not Pharmacy; then `Deny-Pharmacy-In` matches → **dropped at ICU's door**. Port 22 was a good choice for this test: the ICU VM really does listen on SSH, so the timeout proves the NSG blocked it, not a missing service. The replay shows the packet crossing the VNet and stopping at nsg-icu.
- **Test 7, IoT → example.com 443:** DNS works first (platform DNS is always allowed). Then nsg-iot outbound `Deny-Internet-Out` matches → **dropped**. (Also, the subnet is private with no outbound path, a second reason.)

## 4.13 Azure: test workflow (how evidence was produced)

1. **Dry run:** `az vm run-command` runs `nc -z -w5 <dst> <port>` on the source VM; prints CONNECTED or BLOCKED. All 7 matched.
2. **Capture:** a script from Cloud Shell starts `tcpdump` on the capture VM, runs the test on the source VM, stops the capture, and pulls back the `.pcap` and a `tshark` CSV. Allowed tests captured on **vm-ehr** (destination); blocked tests captured on the **source VM** (because blocked packets never reach the destination).
3. **Integrity check:** run-command output is limited to about 4 KB, so the size of each pcap on the VM was compared with the downloaded copy. All 7 matched.
4. **IP flow verify:** `az network watcher test-ip-flow` for all 7 flows, plus portal screenshots.
5. All files downloaded as `evidence.zip`; pcaps opened in Wireshark.

So every Azure result has **three independent pieces of evidence**: live command result, packet capture, IP flow verify naming the rule.

## 4.14 Azure results

| # | Test | Source → Destination | Expected | Observed | Rule | Captured on | pcap size |
|---|---|---|---|---|---|---|---|
| 1 | ICU → EHR, TCP 1433 | 10.0.2.10 → 10.0.10.10 | Allowed | Connected | nsg-servers / Allow-EHR-SQL | vm-ehr | 568 B |
| 2 | ICU → PACS, TCP 11112 | 10.0.2.10 → 10.0.10.11 | Allowed | Connected | nsg-servers / Allow-PACS-DICOM | vm-ehr | 568 B |
| 3 | Pharmacy → EHR, TCP 1433 | 10.0.5.10 → 10.0.10.10 | Allowed | Connected | nsg-servers / Allow-EHR-SQL | vm-ehr | 568 B |
| 4 | Guest → EHR, TCP 1433 | 10.0.8.10 → 10.0.10.10 | Blocked | Timed out | nsg-guest / Deny-Hospital-Out | vm-a (source) | 504 B |
| 5 | Pharmacy → ICU, TCP 22 | 10.0.5.10 → 10.0.2.10 | Blocked | Timed out | nsg-icu / Deny-Pharmacy-In | vm-iot (source) | 504 B |
| 6 | IoT → EHR, TCP 1883 | 10.0.6.10 → 10.0.10.10 | Allowed | Connected | nsg-servers / Allow-IoT-MQTT | vm-ehr | 744 B |
| 7 | IoT → Internet, TCP 443 | 10.0.6.10 → example.com | Blocked | Timed out | nsg-iot / Deny-Internet-Out | vm-iot (source) | 1480 B |

4 allowed flows connected, 3 forbidden flows timed out. **7/7 matched.**

**What the captures show:**
- **Allowed (1, 2, 3, 6):** SYN → SYN-ACK → ACK, then a clean FIN close. In test 1 the SYN-ACK came about **0.05 ms** after the SYN was seen at the server.
- **Blocked (4, 5):** only SYN packets from the source (the first and four retries; 5 SYNs total), no reply. A silent NSG drop.
- **Test 7:** DNS lookup first (through the VM's local resolver 127.0.0.53 → Azure DNS 168.63.129.16), `example.com` resolved to 104.20.23.154 and 172.66.147.243; then SYNs to 443 got no reply. (IP flow verify for test 7 was run against 93.184.215.14; any public address falls under the same Internet deny rule.)

**Notes on the evidence:**
- Test 2 was planned as **Rad-Lab → PACS**, but there is no VM in snet-radlab, so it was run as **ICU → PACS** (also allowed by policy).
- In the portal, IP flow verify could not select the PACS second IP (10.0.10.11), so the **Cloud Shell** result is the evidence for test 2.

## 4.15 The demo flow (from the Azure PDF and slide notes)

**Packet Tracer part** (stay in **Realtime** mode; do the web portal test **before** the failover test):
1. Show the topology and VLAN table.
2. Ping tests: allowed (PC → EHR) and blocked (IoT → EHR).
3. Browser to http://172.16.10.10 from PC-Admin.
4. `ping -t 10.10.99.10` on PC-ICU, then shut Core-Dist-SW1. A few timeouts, then replies continue. `show standby brief` on SW2 shows Active everywhere. Bring SW1 back; it becomes Active again (preempt).
5. ⚠️ Do **not** save the `.pkt` or `write memory` while Core-Dist-SW1 is shut.

**Azure part** (~8 min; **start the 3 VMs first**, because IP flow verify only works on running VMs):
1. **The network:** open `rg-hospital` Overview (one resource group, Central India, no public IPs on VMs); open `vnet-hospital` → address space 10.0.0.0/16 → Settings → Subnets (12 subnets, each with an NSG). Point: each subnet = a department, like a VLAN.
2. **The rules:** open `nsg-servers` → Inbound security rules: Allow-EHR-SQL (1433), Allow-PACS-DICOM (11112), Allow-IoT-MQTT (1883), Deny-Guest-In, Deny-All-In (4000). Point: NSGs replace the ASA ACLs; lower numbers first; anything not allowed is denied.
3. **The proof (IP flow verify),** protocol TCP:
   - Allowed, test 1: vm-ehr, nic-ehr, **Inbound**, local port 1433, remote IP 10.0.2.10, remote port 50000 → *Access allowed by Allow-EHR-SQL*.
   - Blocked, test 4: vm-a, nic-guest, **Outbound**, local port 50000, remote IP 10.0.10.10, remote port 1433 → *Access denied by Deny-Hospital-Out*.
4. **The replay:** play test 1 (teal packets reach EHR) and test 4 (red packets stop at nsg-guest). Point: real traffic captured with tcpdump, not invented.

**Backup plan:** saved IP flow verify screenshots for all 7 tests and the pcaps in Wireshark.

---

# 5. Technical Understanding: why each choice, and the alternatives

For each decision: **What we did → Why → Alternatives → Why not the alternative.**

## 5.1 Why VLAN per department (and not physical separation or one flat LAN)?

- **What:** 10 VLANs, one per department/function.
- **Why:** each VLAN is a separate broadcast domain and subnet, so traffic between departments must pass through a Layer 3 device where we can apply rules. It contains attacks and broadcast storms. The literature (Jassim, Siddique, Sebagabo) all recommend it.
- **Alternatives:** (a) one flat network (fails security and availability; see 1.7); (b) physically separate switches and routers per department (costly, wasteful); (c) subnetting without VLANs (devices on the same switch could still talk at Layer 2).
- **Why VLAN 99 for servers and 101 for the firewall link?** Infrastructure gets its own VLANs so servers are a protected destination and the firewall/edge transit link is separate from users.

## 5.2 Why a collapsed core with two Layer 3 switches?

- **Why:** a small/medium hospital does not need separate core and distribution layers. Combining them saves devices but keeps the redundancy. Layer 3 switches route between VLANs in hardware (fast).
- **Alternatives:** full three-tier (4+ switches; overkill here); a single router doing **router-on-a-stick** (one trunk link carries all inter-VLAN traffic, a bottleneck and a single point of failure).

## 5.3 Why dual uplinks + Spanning Tree?

- **Why:** one cable or one core failure should not cut off a department. Two uplinks create a loop, and STP prevents the loop.
- **Alternatives:** (a) Rapid PVST+ (much faster convergence, ~1-2 s; recommended improvement); (b) MST (groups many VLANs into a few STP instances); (c) a Layer 3 access design (routed uplinks, no STP; needs Layer 3 access switches); (d) stacking or vPC/VSS on real hardware (the two cores act as one logical switch so both uplinks forward; not in Packet Tracer).

## 5.4 Why EtherChannel with LACP between the cores?

- **Why:** two cables as one logical link gives more bandwidth and survives a single cable failure **without** STP blocking one of them (test 22 proves this: Po1 stayed up).
- **Why LACP:** open standard (IEEE), negotiates and detects misconfiguration, works with non-Cisco gear.
- **Alternatives:** PAgP (Cisco-only), static "on" mode (no negotiation, so a misconfigured side can cause a loop), or a single link (single point of failure).

## 5.5 Why HSRP (and not VRRP or GLBP)?

- **Why:** PCs have one gateway address. HSRP gives that address to two switches. It is native on Cisco Packet Tracer, simple, and the Liu et al. paper used it and measured its failover.
- **Why priority 110/100 and preempt:** makes SW1 the predictable Active. Preempt means that after recovery, SW1 returns to Active automatically (test 24), so the network goes back to its designed state.
- **Alternatives:**
  - **VRRP:** open standard; would be chosen in a multi-vendor network.
  - **GLBP:** Cisco-only, both switches forward at the same time (load balancing).
  - **Load-sharing with HSRP:** make SW1 Active for odd VLANs and SW2 for even VLANs (and align STP root to match). We kept SW1 Active for all VLANs, which is simpler but leaves SW2 idle. A good "improvement" answer.
- **Important design point:** the HSRP Active switch should also be the **STP root** for that VLAN, so the forwarding uplink leads straight to the Active gateway. ⚠️ Whether you configured root priority is not stated; check it.

## 5.6 Why OSPF (and passive interfaces)?

- **Why OSPF:** open standard, link-state (fast, loop-free), scales well, standard in campus networks. It lets the edge router learn every department subnet automatically and pick paths through both cores (ECMP).
- **Why passive department VLANs:** no routers live there; Hellos are wasted and a risk. Without passive, the two cores formed **10 separate OSPF adjacencies** over 10 VLANs between the same two switches, which caused the instability in problem #3. With passive, they peer only on VLAN 99 and 101, while still advertising all department subnets.
- **Alternatives:** static routes only (fine for a tiny network, but no automatic failover; every change needs manual edits); **EIGRP** (Cisco's advanced distance-vector; fast, but proprietary); **RIP** (slow, hop-count metric, max 15 hops; outdated).
- **Why static routes for the DMZ and the default route?** The ASA in our build does not run OSPF with the cores (⚠️ not stated, but the static routes imply it). For a single stub network (the DMZ) and a single exit (the ISP), a static route is simplest.

## 5.7 Why ACLs at the core for IoT and Wi-Fi?

- **Why at the core:** the core SVI is where IoT and Wi-Fi traffic first meets a Layer 3 device. Extended ACLs should be placed **close to the source**, so blocked traffic is dropped immediately, before it uses any more of the network.
- **Why on both cores:** either core can be the Active gateway. If the ACL were on SW1 only, a failover to SW2 would silently remove the IoT isolation. (🏥 The report says "Core switches", plural.)
- **Why allow DHCP/DNS:** IoT and Wi-Fi devices still need an address and name resolution from the server farm. The ACL must permit those specific services (DHCP relay and DNS to 10.10.99.11) while denying everything else to hospital subnets.
- **Typical syntax (illustrative only, not your exact config):**
  ```
  ip access-list extended ACL-IOT-ISOLATE
   permit udp any any eq bootps          ! DHCP
   permit udp any host 10.10.99.11 eq domain  ! DNS
   deny   ip any 10.10.0.0 0.0.255.255   ! all hospital subnets
   permit ip any any                     ! Internet and cloud
  interface Vlan60
   ip access-group ACL-IOT-ISOLATE in
  ```
- **Alternatives:** private VLANs (isolate devices even within one VLAN); 802.1X/NAC with dynamic VLAN assignment; putting IoT behind the ASA as another zone.

## 5.8 Why an ASA firewall with a DMZ?

- **Why:** the public web portal must be reachable but is the most exposed server. A **stateful** firewall with a separate DMZ zone means: inside users can reach it; it can only reply; it can never start connections inward (fix #9). Anwar et al. recommend stateful firewalls and correct placement.
- **Why ICMP inspection:** the ASA does not track ICMP by default; without `inspect icmp`, ping replies would be dropped.
- **Alternatives:** router ACLs only (stateless; harder to allow replies correctly); a zone-based firewall on the router (Cisco ZBF); a next-generation firewall with IPS (the proposal mentioned IPS, not implemented).

## 5.9 An important subtlety: Internet traffic does not pass through the ASA

🏥 The report and checklist say Internet traffic is filtered by `WAN_IN` on the edge router, **not** by the ASA.

**Why that happens (my reading of your addressing, ⚠️ verify):** the ASA inside address (10.10.101.253), the edge router (10.10.101.254) and the cores' VLAN 101 SVIs (.1/.2/.3) are all in the **same subnet 10.10.101.0/24**. The ASA 5505's ports are actually built-in switch ports assigned to VLANs, so the edge router's link to the ASA (Et0/0) and the cores' links (Et0/1, Et0/3) all sit in the ASA's inside VLAN. Traffic from the cores to the edge router is therefore **switched at Layer 2 through the ASA's ports, not routed and inspected** by the firewall. Only traffic addressed to the DMZ is routed *to* the ASA (by the static route via .253).

- **Why it was left like this:** it worked, and `WAN_IN` filters inbound Internet traffic at the edge.
- **The proper fix (future work):** put the edge router on the ASA's **outside** interface (security level 0), so all Internet traffic passes through the stateful firewall.

**About NAT (⚠️ unverified):** hospital addresses are private. Pings from guest/IoT to 203.0.113.1 work. Either the edge router does NAT, or the ISP-Router simply has routes back to 10.10.x.x (possible in a simulator, impossible on the real Internet). Check the config so you can answer.

## 5.10 Why DHCP from one central server with helper addresses?

- **Why:** one server for all VLANs is easier to manage than a DHCP pool per switch. `ip helper-address` relays the broadcast across subnets.
- **Alternatives:** DHCP pools on the core switches themselves (IOS DHCP server; simpler but splits management and duplicates config on two switches); static addresses (unmanageable at scale).
- **Single point of failure?** Yes, the DHCP-DNS server is one server. Existing devices keep their lease, but new devices would fail. A second DHCP server with split scopes would fix that (future improvement).

## 5.11 Why VoIP with CME on the edge router, voice VLAN and DSCP trust?

- **CME on the edge router:** Packet Tracer supports telephony-service on 2811/2911 routers; it saves a separate call server.
- **Voice VLAN:** one cable per desk but separate VLANs for phone and PC, so voice can be secured and prioritised separately.
- **DSCP trust:** phones mark voice as high priority; if switches do not trust the mark, they reset it to 0 and voice loses priority.
- **IoT marked DSCP 8:** IoT is low priority (bulk telemetry), so under congestion it should yield to clinical traffic.
- **Alternatives:** Auto-QoS (the proposal mentioned it; not used), CUCM (a full call-manager server), trusting CoS at Layer 2 instead of DSCP.
- **Honest limit:** marking and trust were configured and verified as configured. No performance test under load was done, and `police` is unsupported in Packet Tracer.

## 5.12 Why a simulated cloud site in Packet Tracer?

- **Why:** Kumar et al. and MediNet linked the hospital to a cloud. It shows how clinical systems back up to an off-site location.
- **Why "simulated":** no IPsec tunnel is configured. Traffic is routed and filtered by WAN_IN but not encrypted.
- **Alternative:** a real IPsec site-to-site VPN (crypto maps on the edge router and Azure-VPN-GW). Listed as future work.

## 5.13 Why rebuild in Azure at all?

- **Why:** the literature gap: very few papers rebuild on a real cloud and capture real packets. Real VMs and real packet captures are stronger evidence than a simulator. It also mirrors Gao 2022 (hospital moving to the cloud).
- **Why Azure and not AWS?** The materials do not say why Azure was chosen (⚠️). A fair answer: the team had an Azure for Students subscription. The checklist warns that the old slides said AWS by mistake; the build is **Azure**.

## 5.14 Why subnets + NSGs (default deny) in Azure?

- **Why subnets:** Azure has no VLANs you configure; a subnet is the natural unit of segmentation.
- **Why NSGs:** they are free, built in, stateful, and can be attached per subnet. One NSG per department subnet mirrors one ACL per VLAN.
- **Why default deny (`Deny-All-In` at 4000):** anything forgotten is blocked. Azure's default rules would otherwise allow **all VNet-to-VNet traffic** (`AllowVnetInBound` at 65000), which is the cloud version of a flat network.
- **Why Allow-Bastion-SSH at 100:** `Deny-All-In` overrides Azure's built-in allows, so without an explicit allow, Bastion could not reach any VM.
- **Why explicit deny rules that overlap with deny-all:** so IP flow verify names a specific, readable rule (e.g. `Deny-Pharmacy-In`) as evidence.
- **Why Guest isolation is outbound (`Deny-Hospital-Out` on nsg-guest):** stopping traffic as it **leaves** the guest subnet blocks guests from every hospital address at once, even where some destination has an inbound allow. Filtering close to the source, like the IoT ACL in Packet Tracer.
- **Alternatives:** Azure Firewall (central, logging, FQDN filtering; ~$9-10/day, dropped); Application Security Groups (group VMs by role instead of IP); NSGs on NICs instead of subnets; a third-party firewall appliance (NVA) with User-Defined Routes.

## 5.15 Why block Pharmacy → ICU in Azure but allow departments to talk in Packet Tracer?

- **Azure reason (least privilege):** Pharmacy gets prescriptions from the EHR server, so departments share data **through the servers**, not directly. An infected pharmacy PC cannot spread into the ICU.
- **Packet Tracer:** department-to-department traffic was allowed (test 13). The PT build focused on isolating IoT, Wi-Fi, DMZ and Internet.
- **Be honest:** the two builds use slightly different policies (Table "Differences between the two builds").

## 5.16 Why allow IoT → EHR on TCP 1883 in Azure but block it in Packet Tracer?

- **Azure:** sensor readings should reach the EHR; allowing **only port 1883 (MQTT)** to **only the EHR server** is least privilege, and everything else (including the Internet) is denied.
- **Packet Tracer:** IoT was blocked from all hospital subnets completely (there was no MQTT service to allow).
- This is the other documented difference between the builds. A good line: "In Packet Tracer we isolated IoT completely. In Azure we refined that into least privilege: one port, one destination."

## 5.17 Why 3 VMs with 2 NICs each (and the source-routing fix)?

- **Why:** quota (6 vCPUs) and SKU availability allowed only 3 × 2-vCPU VMs. Giving each VM two NICs in two subnets let 3 machines play 6 roles, without waiting for a quota increase.
- **Why it is fair:** NSG rules apply per subnet/NIC; traffic leaving nic-guest is judged by nsg-guest exactly as from a separate guest PC.
- **Why the `srcroute` fix was needed:** Linux normally sends all traffic out the interface of its main routing table (eth0). If a packet with source 10.0.8.10 left through eth0 (the ICU NIC), Azure would see a source address that does not belong to that NIC and drop it as **spoofed**. `ip rule from 10.0.8.10 lookup 200` forces those packets out eth1.
- **Weakness:** the two roles share one operating system, so this does not test host-level isolation, only network policy.

## 5.18 Why nc listeners instead of real software?

- **Why:** the goal is to test the **network** policy (does port X get through?), not the applications. `nc` is lightweight, free, and fits small VMs.
- **Limit:** proves port-level access only; does not test SQL, MQTT or DICOM behaviour.

## 5.19 Why three kinds of evidence (nc, pcap, IP flow verify)?

- **nc result** shows what the application saw (connected or timed out).
- **pcap** shows what was actually on the wire (handshake or only SYNs).
- **IP flow verify** shows *why*: which NSG rule decided.
- Together they rule out other explanations: e.g., a timeout could be a dead service, but a pcap showing no SYN at the destination plus IP flow verify naming a deny rule proves the NSG blocked it.
- **Why capture blocked tests on the source:** a dropped packet never arrives at the destination, so a destination capture would be empty and prove nothing.

## 5.20 Why build a packet replay page?

- **Why:** Packet Tracer's simulation mode lets you *see* packets; Azure has no equivalent. The page turns the real captures into a visual demo the teacher can follow.
- **Honesty built in:** it replays recorded traffic (not live), sample CSVs are marked as invented, and the real 7 are labelled as real data.

## 5.21 Why test blocked paths and failover (not just "it works")?

- **Why:** the first Packet Tracer build passed every "it works" test and still had **three serious holes**: IoT, the DMZ and the Internet could all reach the patient database (fixes #8, #9, #10). These were only found by testing what should **fail**. The failover test found fix #11 (ASA return route).
- **Main lesson of the project:** *a network is not finished when it works; it is finished when it has been tested against the things it should refuse and the failures it should survive.*

## 5.22 The 11 problems found and fixed (know each one's root cause)

| # | Problem | Root cause (📘 explanation) | Fix |
|---|---|---|---|
| 1 | Link SW2 → firewall was down | Interface(s) administratively down | Brought both ends up |
| 2 | On SW1, VLAN 101 SVI had the same address as the HSRP VIP | An interface IP and the virtual IP must differ; the duplicate breaks HSRP/ARP | Changed SW1's VLAN 101 address to 10.10.101.2 |
| 3 | OSPF neighbours on some VLANs kept dropping / stuck | Cores were forming adjacencies on every VLAN | Made department VLANs passive; peer only on 99 and 101 |
| 4 | Edge router had no OSPF routes; replies never returned | OSPF process had not converged/learned the routes | Restarted the OSPF process; routes appeared |
| 5 | IP phones could not register | CME not enabled; phones did not know where the call manager was | Enabled CME on the edge router; pointed phones' DHCP option at it |
| 6 | No DMZ; nobody could reach the portal | ASA had no DMZ interface/routes; ICMP not inspected | Created DMZ (172.16.10.1), added routes and ICMP inspection |
| 7 | ASA inside rule blocked the portal | INSIDE_ACL lacked a permit | Allowed HTTP to the portal and ping |
| 8 | IoT/Wi-Fi ACLs existed but were not applied; IoT could reach EHR | An ACL does nothing until applied with `ip access-group` on an interface; also had permissive lines | Applied both ACLs on the VLAN interfaces; removed lines letting IoT in |
| 9 | DMZ web server could reach EHR | No restriction on DMZ-initiated traffic | Added DMZ_IN: server can only answer web requests |
| 10 | Internet side could reach EHR on port 80 | No inbound filter on WAN port (and Internet traffic does not pass the ASA) | Added WAN_IN on edge router's WAN port |
| 11 | ASA's return route pointed to SW1's own IP; DMZ broke when SW1 failed | Static route to a physical address, not the virtual one | Pointed the route at the HSRP VIP |


---

# 6. Practical Examples and Analogies

## 6.1 One hospital-building analogy for the whole project

Imagine the network is a **hospital building**:

| Network part | Building analogy |
|---|---|
| VLANs | Separate wards with their own locked doors |
| Access switches | The corridor on each ward |
| Core switches | The central lift lobby that connects all wards |
| Two cores + HSRP | Two lift lobbies; the signs always say "Main Lobby", whichever one is open |
| Dual uplinks + STP | Two staircases from each ward; one is kept locked so people do not walk in circles, and unlocked if the other collapses |
| EtherChannel | A double door between the two lobbies; if one door jams, people use the other |
| OSPF | The building's live map that updates itself when a corridor is closed |
| ACLs | Security guards at ward doors with a list of who may enter |
| ASA firewall | The main security desk with a visitor logbook (stateful: remembers who came in, lets them leave) |
| DMZ | The public reception lobby: the public can enter, but it has no door into the wards |
| WAN_IN | The guard at the street entrance who only lets in the ambulance service (cloud site) and people returning from errands they were sent on |
| DHCP | Reception handing out a room number and directions to every new arrival |
| DNS | The hospital directory: "Radiology → 3rd floor" |
| Syslog | The CCTV control room where every camera's recording is stored |
| QoS | Emergency lane: ambulances (voice, ICU alerts) go first; delivery vans (IoT bulk data) wait |
| Voice VLAN | A dedicated intercom line on the same desk as the computer |
| Azure | Moving to a rented, managed building: you do not build lifts and corridors any more; you only set who may enter which room (NSGs) |
| NSG default deny | Every room locked by default; keys issued only for the doors you need |
| IP flow verify | Asking the building's security system "would this badge open this door, and which rule says so?" |
| Packet capture | CCTV footage proving who knocked and whether the door opened |

## 6.2 Analogies for individual concepts (use in the presentation)

- **HSRP:** "Two receptionists share one desk phone number. Normally A answers. If A goes home sick, B answers the same number. Callers never notice." (Preempt: when A returns, A takes the phone back.)
- **STP:** "Two roads into a village, but one has a barrier so traffic does not loop. If the main road floods, the barrier lifts."
- **EtherChannel:** "A two-lane bridge. If one lane closes for repair, the bridge stays open."
- **Stateful firewall:** "A bouncer who remembers your face. If you went out, you can come back in. A stranger cannot."
- **Stateless ACL:** "A bouncer with no memory; he checks each person only against a list."
- **Default deny:** "Guest list only. If your name is not on the list, you do not enter, even if nobody wrote 'ban this person'."
- **Silent drop:** "You knock on a door and nobody answers; you knock again and again (SYN retries), then give up. Nobody tells you 'go away'."
- **TCP handshake:** "Phone call: 'Hello, can you hear me?' (SYN) 'Yes, can you hear me?' (SYN-ACK) 'Yes' (ACK). Then you talk. 'Bye' / 'Bye' (FIN)."
- **DHCP relay:** "A new patient asks the ward nurse for a bed. The nurse phones central admissions (the DHCP server in another building) and passes the answer back."
- **DMZ:** "A shop window: customers can look and buy, but cannot walk into the stock room."
- **IoT isolation:** "Vending machines in the corridor are useful, but you don't give them keys to the pharmacy."
- **3 VMs, 6 roles:** "One actor wearing two badges in two different rooms. The guard at each room checks the badge, not the face, so the test of the doors is still fair."

## 6.3 Real-world examples you can cite

📘 These are well-known general examples (not from your materials). Use them carefully and generally, without exact figures you cannot back up:

- **Ransomware in hospitals:** hospitals worldwide have had systems locked by ransomware that spread across flat networks. Segmentation limits how far it spreads. This is why IoT and guest Wi-Fi must never reach the EHR.
- **Insecure medical IoT:** many medical devices run old operating systems that cannot be patched, which is why the usual advice is to isolate them in their own segment.
- **Public web servers get attacked first:** that is why every enterprise puts them in a DMZ.
- **Cloud migration:** many hospitals now host records and backups in the cloud; security groups replace physical firewalls (this mirrors Gao 2022 in your survey).

## 6.4 Ready-made demo explanations (say these while showing)

1. **When the failover ping shows timeouts:** "Here I've switched off the whole main core switch. You can see about five requests timing out. That is HSRP noticing the Active switch is gone and Spanning Tree opening the backup uplinks. Now replies are back, through Core-Dist-SW2. A doctor would see a few seconds' pause, not an outage."
2. **When showing `show standby brief` on SW2:** "Every VLAN, from 10 to 101, now says Active, local. SW2 has taken over all ten gateways."
3. **When showing the portal loads but ping to the portal fails** (⚠️ only if that is what your build actually does): "The firewall lets the web page through, but not the ping. It filters by the type of traffic, not just the address."
4. **When showing IP flow verify:** "Azure itself tells us this flow is denied and names the rule: Deny-Hospital-Out on nsg-guest. That is the cloud equivalent of the ACL."
5. **When playing the replay:** "These are real packets captured with tcpdump in Azure. Teal packets reach the EHR. Red packets stop at the guest NSG; you can see five SYN attempts and no reply."

---

# 7. Presentation Preparation

## 7.1 The 30-second elevator pitch

> "A hospital network carries patient records, scans, phone calls, IoT readings and guest Wi-Fi all at once. On a flat network, one infected device or one failed switch can affect patient care. We designed a network that is segmented, secure and redundant, and built it twice: in Cisco Packet Tracer with VLANs, HSRP, OSPF, an ASA firewall and a DMZ, and in Microsoft Azure with subnets and default-deny NSGs. We tested allowed paths, blocked paths and failures. All 24 Packet Tracer checks passed, a whole core switch can fail with only about five lost pings, and all 7 Azure tests matched the policy, each proved by a packet capture and Azure's IP flow verify."

## 7.2 Slide-by-slide script (matches your 18-slide deck)

| Slide | Title | What to say (key points) | Time |
|---|---|---|---|
| 1 | Title | Team; one network, built twice, tested both | 0:20 |
| 2 | Abstract | Problem in one line; two builds; three headline numbers: 24/24, ~5 pings, 7/7 | 0:40 |
| 3 | Introduction | Three needs: keep working, keep apart, important traffic first; flat network fails all three | 0:45 |
| 4 | Literature survey | 14 papers in 4 groups; Liu for core + failover test; IoT papers → isolate IoT; Anwar firewalls; Gao cloud | 1:00 |
| 5 | Research gaps | Simulation only; only "it works" tests; failover not tested → what we add | 0:40 |
| 6 | Proposed method | Five steps; Part A Packet Tracer (devices); Part B Azure (policy) | 0:40 |
| 7 | PT architecture | Collapsed core; dual uplinks; ASA + DMZ; edge, ISP, simulated Azure; server VLAN | 1:00 |
| 8 | VLAN plan | One /24 per department; .1/.2/.3 pattern; priorities 110/100 | 0:45 |
| 9 | Security policy | Allowed vs blocked lists; enforced in three places | 0:45 |
| 10 | Azure architecture | One VNet, 12 subnets, 10 NSGs; 3 VMs, 6 roles and why it's fair | 1:00 |
| 11 | NSG rules | Default deny; priorities; Pharmacy→ICU blocked (least privilege); differences from PT | 0:45 |
| 12 | Technology used | Tools left; protocols right; the "key five": VLANs, OSPF, HSRP, ACL+firewall, VoIP | 0:30 |
| 13 | PT results | 24 checks; three holes found by testing; 11 fixes | 0:45 |
| 14 | Failover | Live demo: ping -t, shut SW1, ~5 lost, SW2 Active, recovery with preempt | 1:30 |
| 15 | Azure results | 4 allowed connected, 3 blocked timed out; IP flow verify named each rule | 0:45 |
| 16 | Packet captures | Handshake vs repeated SYNs; replay page demo | 1:00 |
| 17 | Conclusion | One line per build; biggest lesson "test what should fail"; future work; honest differences | 0:45 |
| 18 | References | 14 papers | 0:10 |

**Total ≈ 13-14 minutes plus demo.** Agree beforehand who presents which slides. A natural split for three people: (1) Slides 1-6 (problem, survey, method); (2) Slides 7-9, 12-14 (Packet Tracer + live failover); (3) Slides 10-11, 15-17 (Azure + replay + conclusion).

## 7.3 Things the slides must NOT say (from your checklist)

- Do **not** say AWS; it is **Azure**.
- Do **not** claim a WLC, Auto-QoS or "rate-limited IoT".
- Say "**collapsed core/distribution (2 switches)**", not four core/distribution switches.
- Do not call the Packet Tracer cloud link an encrypted VPN; it is a **simulated** VPN, no IPsec.
- Do not say Internet traffic goes through the ASA; it is filtered by **WAN_IN** on the edge router.
- Do not say NAT is configured unless you have checked it.
- In Azure, say "3 VMs play 6 roles" and "the services are simple nc listeners".

## 7.4 How to sound confident

1. **Lead with the number.** "24 of 24 passed." "7 of 7 matched." "About 5 pings lost."
2. **Use "we tested" rather than "it should".** Every claim in your report has a test behind it.
3. **Volunteer the limits before they are asked.** Saying "The VPN is simulated; there's no IPsec" first shows command of the project. It turns a weakness into a sign of honesty.
4. **Use the problem → fix stories.** "Our first build passed every 'it works' test, but IoT could reach the patient database. We only found that because we tested what should fail." Faculty love this.
5. **When you do not know:** "That detail isn't something we measured; what we did test is…" Never invent numbers.

## 7.5 Live-demo checklist

Before:
- [ ] Azure: start all 3 VMs (IP flow verify needs running VMs). Allow time; check they are "Running".
- [ ] Open tabs: rg-hospital, vnet-hospital → Subnets, nsg-servers → Inbound rules, Network Watcher → IP flow verify, `packet-replay.html` (final version, without Tier labels / Azure Firewall switch).
- [ ] Packet Tracer: open the `.pkt`, **Realtime** mode, confirm all links green/orange (no red).
- [ ] Backup: screenshots of all 7 IP flow verify results; pcaps ready in Wireshark; screenshot of the failover ping.

During (Packet Tracer):
1. Web portal test **first** (PC-Admin browser → http://172.16.10.10).
2. Then failover: `ping -t 10.10.99.10` on PC-ICU, shut Core-Dist-SW1, show recovery, `show standby brief` on SW2, bring SW1 back.

After:
- [ ] Do **not** save the `.pkt` or `write memory` while SW1 is shut.
- [ ] Deallocate the Azure VMs to save credit.

---

# 8. Viva Preparation

Questions go from basic to tricky. Each has an answer and likely follow-ups (→). Answers marked ⚠️ depend on something you should confirm in the `.pkt`.

## 8.1 Level 1: Basic (concepts and project overview)

**Q1. What is your project in one sentence?**
A: We designed a segmented, secure and redundant hospital network, built it in Cisco Packet Tracer and again in Microsoft Azure, and proved with tests that allowed paths work, forbidden paths are blocked, and it survives failures.
→ *Why build it twice?* The Packet Tracer build shows traditional on-premises design with real Cisco configs; the Azure build shows the same policy on a real cloud with real packets, which fills a gap in the literature.

**Q2. What problem does it solve?**
A: A flat hospital network lets any device reach any other (one infected device spreads everywhere) and has a single gateway (one failure stops everything). It also cannot prioritise voice or alerts. Our design fixes all three: segmentation, redundancy, QoS.

**Q3. What is a VLAN? Why one per department?**
A: A logical LAN inside a switch; a separate broadcast domain. One per department so traffic between departments must cross a Layer 3 device where we apply rules, and broadcasts/attacks stay contained.
→ *How many VLANs?* 10: 10, 20, 30, 40, 50, 60, 70, 80, 99, 101.
→ *What is VLAN 101?* The firewall inside link (cores, ASA inside, edge router).

**Q4. Access port vs trunk port?**
A: Access carries one VLAN untagged to an end device. Trunk carries many VLANs tagged with 802.1Q between switches. Our uplinks are trunks.
→ *What is the native VLAN?* The VLAN sent untagged on a trunk; default VLAN 1.

**Q5. What is a subnet mask? What does /24 mean?**
A: It separates network and host bits. /24 = 255.255.255.0, 256 addresses, 254 usable hosts.
→ *Why /30 on the ISP link?* Exactly 2 usable hosts for a point-to-point link.

**Q6. What is a default gateway? What is yours?**
A: The router address a host sends off-subnet traffic to. Ours is `.1` in every VLAN, an HSRP virtual IP.

**Q7. What is DHCP and how did you use it?**
A: Automatic IP configuration (DORA). One server at 10.10.99.11 serves all VLANs; core SVIs relay requests with `ip helper-address`.
→ *Why is a helper needed?* DHCP Discover is a broadcast, and routers do not forward broadcasts.

**Q8. What is DNS?**
A: Translates names to IPs. Same server, 10.10.99.11. In Azure, platform DNS at 168.63.129.16.

**Q9. What is a firewall? Which one did you use?**
A: A device enforcing a security policy between zones. A Cisco ASA 5505, stateful, with inside (level 100) and DMZ (level 50).

**Q10. What is a DMZ?**
A: A separate zone for public-facing servers. Our web portal at 172.16.10.10 can be reached by hospital users but cannot start connections into the hospital.

**Q11. Which devices did you use?**
A: 2 × Cisco 3560 (cores), 7 × 2960 (6 departments + server farm; plus DMZ-SW and Azure-VNet-SW in the topology), ASA 5505, 2911 routers (edge, ISP, Azure-VPN-GW), 3 servers + web portal + 2 simulated cloud servers, PCs, laptops, printers, 2 IP phones, patient monitor, temperature sensor, Wi-Fi AP, guest phone, staff laptop.

**Q12. What is OSPF?**
A: An open-standard link-state routing protocol. Routers share link-state information and each runs Dijkstra's SPF algorithm to find lowest-cost paths.

**Q13. What is HSRP?**
A: Cisco's first-hop redundancy protocol. Two switches share a virtual IP/MAC. Highest priority is Active; the other is Standby and takes over if the Active fails.
→ *Your priorities?* SW1 110 (Active), SW2 100 (Standby), preempt on.

**Q14. What is an ACL?**
A: An ordered list of permit/deny rules, checked top-down, first match wins, implicit deny at the end.
→ *Standard vs extended?* Standard: source IP only. Extended: source, destination, protocol, port. Ours are extended (they block by destination and allow DHCP/DNS by port).

**Q15. What is Microsoft Azure? What is a VNet? An NSG?**
A: Microsoft's cloud. A VNet is your private network in Azure (ours 10.0.0.0/16). An NSG is a stateful list of allow/deny rules attached to a subnet or NIC.

**Q16. How many tests and what were the results?**
A: Packet Tracer: 24 checks (11 basic, 9 allowed/blocked, 4 failover), all passed. Azure: 7 tests (4 allowed, 3 blocked), all matched.

**Q17. What is VoIP? How does it work in your network?**
A: Voice over IP. CME on the edge router registers two 7960 phones (1001 Admin, 1002 ICU). Phones use voice VLAN 70, get the call-manager address via DHCP, download config by TFTP, and register. Calling 1002 from 1001 rings the phone.

**Q18. What is QoS? What did you configure?**
A: Prioritising important traffic. DSCP trust on access and core ports (phones' marks kept) and marking IoT traffic as DSCP 8 (low priority) at the core.

**Q19. What is Packet Tracer? What are its limitations?**
A: Cisco's network simulator. It supports a subset of IOS: no `police` (so no rate limiting), the ASA does not accept `logging` commands, timing is not real time.

**Q20. What is Syslog?**
A: Centralised logging. Cores and the edge router send logs to 10.10.99.12. We observed logs from Core-Dist-SW1 and the edge router.

## 8.2 Level 2: Intermediate (how and why)

**Q21. Explain your IP addressing scheme.**
A: 10.10.X.0/24 where X is the VLAN number. `.1` HSRP virtual gateway, `.2` SW1, `.3` SW2. Servers 10.10.99.10/.11/.12. DMZ 172.16.10.0/24. ISP 203.0.113.0/30. Cloud 192.168.10.0/24. Azure 10.0.0.0/16 with 10.0.N.0/24 per department.
→ *Why private addressing?* Not routable on the Internet; free to use internally; recommended by Siddique 2011.
→ *Why 203.0.113.x?* It is the TEST-NET-3 documentation range, so it never clashes with a real public address.

**Q22. Why a collapsed core?**
A: A hospital of this size does not need separate core and distribution layers. Combining them into two L3 switches saves devices while keeping redundancy.

**Q23. How does inter-VLAN routing work in your design?**
A: Each core has an SVI per VLAN (e.g., `interface Vlan20`, 10.10.20.2). Routing between SVIs happens inside the switch in hardware.
→ *Alternative?* Router-on-a-stick; a bottleneck and single point of failure.
→ *Evidence?* Ping replies show TTL=127: one routed hop.

**Q24. Why do you need Spanning Tree?**
A: Each access switch has two uplinks, creating Layer 2 loops. Ethernet has no TTL, so frames would loop forever (broadcast storm). STP blocks one uplink and unblocks it if the active one fails.
→ *Which STP?* PVST+, one tree per VLAN.
→ *How is the root chosen?* Lowest bridge ID (priority, then MAC). ⚠️ Know which core is root in your build.

**Q25. What is EtherChannel and why LACP?**
A: Bundles links into one logical link (Po1). More bandwidth, survives a cable failure, and STP does not block a member. LACP is the IEEE standard and negotiates safely.
→ *What does `Po1(SU)` mean?* S = Layer 2, U = in use. `(P)` = bundled; `(D)` = down.

**Q26. Why OSPF only on VLAN 99 and 101? What is a passive interface?**
A: Passive = network still advertised, but no Hellos, no neighbours. No routers live in department VLANs. Peering on every VLAN created 10 adjacencies between the same two switches and caused dropping/stuck neighbours (problem #3).
→ *Is the department subnet still reachable?* Yes, passive interfaces are still advertised; check 7 shows the edge router has routes to every department through both cores.

**Q27. Why both OSPF and static routes?**
A: OSPF for the internal subnets among cores and edge router. Static routes for the DMZ (behind the ASA, which ⚠️ does not run OSPF with the cores in our build) and the default route to the ISP. Static is simplest for a single stub network or single exit.

**Q28. How does HSRP fail over? What triggers it?**
A: The Active sends Hellos (default every 3 s). If the Standby hears none for the hold time (default 10 s), it becomes Active, takes the virtual IP and MAC, and sends gratuitous ARP so switches update their MAC tables.
→ *Did you change timers?* ⚠️ Not stated; assume defaults unless you checked.
→ *What is preempt?* Lets a higher-priority router reclaim Active. Our SW1 reclaimed Active after recovery (test 24).

**Q29. Why did the PC not notice the failover?**
A: Its gateway is the virtual IP 10.10.20.1, whose MAC is the HSRP virtual MAC. Both stay the same; only the physical switch answering changes.

**Q30. What were the failover results?**
A: Uplink failure: ~5 pings lost, then Gig0/2 took over. One EtherChannel cable: Po1 stayed up, no loss. Whole SW1: ~5 pings lost, SW2 Active for all 10 VLANs, Azure site and DMZ still reachable. SW1 back: Active again (preempt).

**Q31. How is IoT isolated in Packet Tracer?**
A: ACL-IOT-ISOLATE on the VLAN 60 SVIs of both cores. IoT may use DHCP and DNS and reach the Internet/cloud; it may not reach any hospital subnet. Test 17: monitor ping to EHR and PC-ICU → unreachable. Test 16: ping to 203.0.113.1 → replies. Also marked DSCP 8.
→ *Why on both cores?* Either can be Active after a failover.

**Q32. Why must IoT still be allowed DHCP and DNS?**
A: Otherwise IoT devices could not get an IP address or resolve names, and the DHCP/DNS server is in the server VLAN (a hospital subnet).

**Q33. Explain the ASA security levels.**
A: inside 100, DMZ 50. Traffic from higher to lower is allowed by default; lower to higher needs an ACL. ACLs (INSIDE_ACL, DMZ_IN) refine this.

**Q34. Why did you need ICMP inspection?**
A: The ASA does not statefully track ICMP by default, so echo replies coming back would be dropped. `inspect icmp` lets replies back for pings that were allowed out.

**Q35. Why can the DMZ server not reach the EHR?**
A: DMZ (50) → inside (100) is lower-to-higher, and DMZ_IN only permits replies to web requests. Test 19: portal → EHR/PC-ICU fails. This protects patient data if the web server is hacked.

**Q36. How is the Internet blocked from the hospital?**
A: WAN_IN on the edge router's WAN interface: only the simulated Azure subnet and replies to hospital-initiated traffic may enter. Test 20: ISP router ping and telnet to port 80 → fail.

**Q37. What is the voice VLAN and why?**
A: A second VLAN (70) on the same access port. The phone tags its traffic with VLAN 70; the PC behind it uses the data VLAN. One cable per desk, but voice is separated and prioritised. `show vlan brief` shows Fa0/1 on SW-ICU in VLAN 20 and VLAN 70.

**Q38. What does "trust DSCP" mean?**
A: The switch keeps the DSCP value a device (the phone) put in the packet, instead of resetting it to 0. Check 11 confirms `trust state: trust dscp`.
→ *What DSCP do phones use?* 📘 Typically EF (46) for voice. ⚠️ Not shown in your materials.
→ *What is DSCP 8?* CS1, low priority/scavenger. We used it for IoT.

**Q39. How did you map Packet Tracer to Azure?**
A: VLANs → subnets; routers/OSPF → Azure's built-in gateway at .1 and system routes; ASA/ACLs → one NSG per subnet; DMZ → snet-dmz (no web server yet); servers → servers subnet; IoT isolation → IoT subnet with strict NSG; Wi-Fi → Guest and Staff subnets; DHCP/DNS → provided by Azure; management → Azure Bastion.

**Q40. What did you leave out in Azure and why?**
A: HSRP, OSPF, STP, EtherChannel, QoS, VoIP phones, Syslog server, ISP router, VPN. They have no meaning in this Azure build: Azure handles routing and redundancy inside the platform, and the teacher's brief excluded an on-premises side and VPN.

**Q41. How do NSG priorities work?**
A: 100-4096; lower number is checked first; first match wins. Every NSG: Allow-Bastion-SSH at 100, Deny-All-In at 4000. Azure's default rules (65000+) come after ours.

**Q42. Why do you need Deny-All-In if Azure has a default deny?**
A: Azure's default inbound rules **allow all VNet traffic** (AllowVnetInBound at 65000) before the final DenyAllInBound (65500). Without our rule at 4000, every subnet could talk to every other: a flat network. Deny-All-In enforces true default deny.

**Q43. Why the Allow-Bastion-SSH rule?**
A: Deny-All-In would also block Bastion's SSH. The rule allows SSH from Bastion (the Azure PDF names the source 168.63.129.16) so admins can still log in, without public IPs.

**Q44. What is IP flow verify?**
A: A Network Watcher tool. You give it a VM/NIC, direction, protocol, local/remote IP and port; it says allowed or denied and names the NSG rule. It only works on running VMs.

**Q45. How did you capture packets? Why on the source for blocked tests?**
A: tcpdump on a VM during each test, saved as .pcap and converted to CSV with tshark. Blocked traffic never reaches the destination, so a capture there would be empty; capturing on the source shows the SYNs leaving with no reply.

**Q46. What does an allowed capture look like vs a blocked one?**
A: Allowed: SYN, SYN-ACK, ACK, then FIN close. Blocked: only SYNs (first + 4 retries), no reply, then timeout. That is a silent NSG drop.

## 8.3 Level 3: Advanced and highly technical

**Q47. Walk me through every step of a ping from PC-ICU to the EHR, including Layer 2.**
A: (Section 1.5) Subnet check → ARP for 10.10.20.1 → Active switch replies with HSRP virtual MAC → frame tagged VLAN 20 up the forwarding uplink → SW1 routes Vlan20 → Vlan99, TTL 128→127 → ARP for 10.10.99.10 if needed → delivered via Server-Farm-SW → reply via 10.10.99.1.

**Q48. What is the HSRP virtual MAC for VLAN 20?**
A: 📘 For HSRPv1, `0000.0c07.acXX`, XX = group number in hex. Group 20 = 0x14 → `0000.0c07.ac14`. (HSRPv2: `0000.0c9f.fXXX`.) ⚠️ Your version is not stated; group numbers equal VLAN numbers per your screenshot.

**Q49. Why should the STP root bridge match the HSRP Active?**
A: Otherwise frames from an access switch may travel to SW2 first (forwarding uplink) and then cross Po1 to reach SW1 (Active gateway): a suboptimal path. Aligning root and Active makes the forwarding uplink point straight at the gateway. ⚠️ Check whether you set `spanning-tree vlan X root primary` on SW1.

**Q50. Why did about 5 pings get lost? Could it be zero?**
A: During failover the network waits for HSRP's hold timer and for STP to move the backup port to forwarding. Each lost ping is one echo that fell in that gap. It can be reduced: Rapid PVST+ (sub-second to ~2 s), HSRP sub-second timers (e.g. hello 200 ms, hold 750 ms with HSRPv2/msec), BFD, or object tracking. In a simulator, exact timings are not real time, so we report lost pings, not seconds.
→ *Liu et al. measured?* Under six seconds with HSRP when the core switch was powered off.

**Q51. Problem #2: what happens if an SVI address equals the HSRP VIP?**
A: The VIP must be different from both physical addresses. If SW1's real interface also owns the VIP, ARP replies conflict (real MAC vs virtual MAC), and when SW1 fails, SW2 cannot cleanly own the address. We changed SW1's VLAN 101 address to 10.10.101.2 to match the pattern.

**Q52. Problem #11: why did the DMZ break when SW1 failed?**
A: The ASA's static route back to the hospital pointed to 10.10.101.2 (SW1's real IP). When SW1 died, the next hop vanished; replies from the portal had nowhere to go. Pointing it at the VIP 10.10.101.1 means whichever core is Active receives them. Lesson: redundancy must be designed end to end; every static route should point at a virtual address.

**Q53. Explain OSPF neighbour states and what FULL means.**
A: Down → Init (heard a Hello) → 2-Way (saw itself in neighbour's Hello; DR/BDR elected here) → ExStart (master/slave) → Exchange (DBDs) → Loading (LSR/LSU) → FULL (databases synchronised). Our check 6 shows FULL on VLAN 99 and 101.
→ *Between DROTHERs on a broadcast network?* They stay in 2-Way; only DR/BDR go FULL with everyone. That's normal.

**Q54. What is OSPF cost? How did the edge router choose paths?**
A: Cost = reference bandwidth (default 100 Mbps) / interface bandwidth. The edge router saw equal-cost paths through both cores and installed both (ECMP), as check 7 shows.

**Q55. What is administrative distance? If a static and an OSPF route to the same prefix exist, which wins?**
A: A trust value; lower wins. Static (1) beats OSPF (110). That's why you should not add a static route for a subnet OSPF already learns unless you mean to override it (a "floating static" uses a higher AD as a backup).

**Q56. Why are ACLs placed inbound on the SVI and not outbound?**
A: Extended ACLs belong close to the source; inbound on VLAN 60's SVI drops IoT traffic the moment it reaches the router, regardless of destination VLAN. Outbound, you would need an ACL on every destination SVI. ⚠️ Confirm direction in your config.

**Q57. Is an ACL stateful? How does WAN_IN allow "replies"?**
A: Standard IOS ACLs are stateless. To allow replies, an ACL usually permits TCP with the `established` keyword (ACK or RST bit set) and ICMP `echo-reply`. This is weaker than true stateful inspection (an attacker can craft packets with ACK set). ⚠️ Check how your WAN_IN does it. Better alternatives: reflexive ACLs, CBAC, zone-based firewall, or routing Internet traffic through the ASA.

**Q58. Does Internet traffic pass through your ASA? Why not?**
A: No. It is filtered by WAN_IN on the edge router. ⚠️ My reading: the ASA inside, edge router and core VLAN 101 SVIs are on the same 10.10.101.0/24, and the ASA 5505's ports are switch ports in its inside VLAN, so core-to-edge traffic is just switched through the ASA without inspection. Future work: put the edge router on the ASA's outside interface.

**Q59. Without NAT, how do private hosts reach 203.0.113.1?**
A: ⚠️ In a simulator, the ISP router can be given routes to 10.10.0.0 (or a default route back to the hospital), so private addresses work. On the real Internet, ISPs drop RFC 1918 addresses, so NAT/PAT on the edge router would be mandatory. Check `show run | include nat`.

**Q60. Your "VPN" is simulated. What would a real one need?**
A: IPsec site-to-site: IKE phase 1 (ISAKMP policy: encryption, hash, authentication with pre-shared key, DH group, lifetime), IKE phase 2 (transform set: ESP-AES, ESP-SHA-HMAC), a crypto ACL defining interesting traffic (10.10.0.0/16 ↔ 192.168.10.0/24), a crypto map applied to the WAN interface on both peers, and a NAT exemption for that traffic.

**Q61. Explain DHCP relay in detail. How does the server know which pool to use?**
A: The SVI with `ip helper-address 10.10.99.11` converts the client's broadcast into a unicast to the server, putting its own interface IP (e.g. 10.10.20.2 or the receiving SVI's address) in the **giaddr** field. The server picks the pool whose subnet contains giaddr. Both cores relay, so the server may get two copies; it answers both and the client takes the first offer.

**Q62. How do phones find CME?**
A: DHCP option 150 in the voice pool gives the TFTP/call-manager address. The phone downloads its config file (SEP<MAC>.cnf.xml) by TFTP and registers (SCCP) with CME, which gives it its directory number (1001 or 1002).

**Q63. What does DSCP trust protect against, and where should the trust boundary be?**
A: Untrusted devices could mark their own traffic as EF to get priority. The trust boundary should be as close to the source as possible but only on trusted devices (e.g. trust only when a Cisco phone is detected via CDP: `mls qos trust device cisco-phone`). We trusted DSCP on access and core ports.

**Q64. In Azure, explain the two-NSG evaluation for ICU → EHR.**
A: nsg-icu outbound (no custom outbound deny → default AllowVnetOutBound) → allowed; then nsg-servers inbound: Allow-EHR-SQL (TCP 1433 from department subnets) → allowed. The return SYN-ACK is allowed because NSGs are stateful.

**Q65. Why does IP flow verify for test 4 report the outbound rule on the guest NIC, not the inbound rule on servers?**
A: The flow is denied first at nsg-guest outbound (Deny-Hospital-Out). It never reaches nsg-servers. IP flow verify was run on vm-a/nic-guest, direction Outbound, so it names the deciding rule there.

**Q66. Why did IoT → Internet time out instead of failing instantly? And why did DNS work?**
A: NSGs drop silently, so the SYNs simply go unanswered. DNS to 168.63.129.16 is platform traffic Azure always allows (NSG rules do not block it), so name resolution worked first. The VM's resolver at 127.0.0.53 never leaves the VM.

**Q67. If the IoT subnet is a private subnet with no outbound path anyway, why add Deny-Internet-Out?**
A: Defense in depth (if someone later adds a NAT gateway or public IP, the rule still blocks it), it documents intent, and it makes IP flow verify name a meaningful rule. Note: during setup a NAT gateway *was* attached temporarily, together with a temporary allow rule `TEMP-Setup-Web-Out` at priority 150, and both were removed afterwards. That is exactly the situation where a permanent deny rule protects you if someone forgets to clean up.

**Q68. How did 2 NICs on one VM avoid Azure dropping traffic as spoofed?**
A: Linux would send everything out eth0 by default. A packet with source 10.0.8.10 leaving through nic-icu would carry an IP not assigned to that NIC; Azure drops it. The `srcroute` systemd service adds `ip rule from 10.0.8.10 lookup 200` (and 10.0.5.10 on vm-iot) so those packets use routing table 200 and leave via eth1. Tests used `nc -s <ip>` to pick the source.

**Q69. Why was test 2 run from ICU and not Rad-Lab?**
A: No VM sits in snet-radlab (only a spare unattached NIC). The policy allows ICU → PACS too, so we ran it from ICU. And because the portal could not select the second IP 10.0.10.11, the Cloud Shell `test-ip-flow` result is the evidence.

**Q70. Your pcaps are 568 B and 504 B. Can you explain those sizes?**
A: (My derivation, consistent with your numbers.) A pcap has a 24-byte file header and a 16-byte header per packet. With `tcpdump -i any` (Linux "cooked" SLL2 header of 20 bytes), a SYN is 20+20+40 (TCP with options) = 80 bytes, so blocked: 24 + 5 × (16+80) = **504 B** = 5 SYNs. Allowed: SYN 80 + SYN-ACK 80 + four packets of 72 (ACK, FIN, FIN, ACK) = 448, + 6 × 16 = 96, + 24 = **568 B** = exactly 6 packets: a 3-way handshake and a 3-packet close. Only use this if confident; it's a strong answer.

**Q71. Test 1's SYN-ACK came 0.05 ms after the SYN. Is that the network latency?**
A: No. The capture was on the server, so 0.05 ms is the time the server's kernel took to answer, not the round trip across the VNet.

**Q72. Why does the report say 21 policy rules if the counts add up to 41?**
A: Total rules = 7+3+5+5+6+7 + 4×2 = 41. Every NSG has the 2 shared rules (Allow-Bastion-SSH and Deny-All-In) = 20. 41 − 20 = 21 policy-specific rules.

**Q73. What are Azure's 5 reserved addresses per subnet?**
A: .0 network, .1 default gateway, .2 and .3 Azure DNS mapping, .255 broadcast. So VMs start at .4; ours use .10/.11.

**Q74. Is an NSG a firewall? How does it compare with the ASA and Azure Firewall?**
A: It is a stateful layer 3/4 packet filter (5-tuple), distributed per subnet/NIC, free. The ASA is a stateful firewall with zones, inspection engines and logging. Azure Firewall adds central policy, FQDN/application rules, threat intelligence and logging, at a cost (we dropped it at ~$9-10/day). NSGs cannot filter by domain name or inspect payloads.

## 8.4 Level 4: Tricky and "gotcha" questions

**Q75. Your policies are different in the two builds. Isn't that inconsistent?**
A: Yes, and we documented it openly (Differences table). IoT → EHR: blocked entirely in PT, allowed on TCP 1883 only in Azure. Department ↔ department: allowed in PT, Pharmacy → ICU blocked in Azure. Redundancy: tested by us in PT, handled by the platform in Azure. Evidence: ping/show commands vs pcaps + IP flow verify. The Azure policy is a refinement toward least privilege.

**Q76. 3 VMs for 6 roles: isn't that cheating?**
A: The test is of **network policy**, which Azure applies per subnet/NIC. A packet from nic-guest is judged by nsg-guest exactly as if from a separate computer. What it doesn't test is OS-level isolation. It was forced by quota (6 vCPUs, only B2ats_v2 available).

**Q77. Your services are just `nc` listeners. So you didn't test an EHR?**
A: Correct, and we say so. The tests prove which ports the network allows or blocks. Application behaviour is out of scope.

**Q78. You claim QoS, but did you prove voice gets priority?**
A: We configured and verified DSCP trust (check 11) and IoT marking. We did not run a congestion test. Packet Tracer cannot police, so IoT is not rate limited.

**Q79. Your proposal said rate-limited IoT, NAT, IPS, WLC, Auto-QoS and RFID. Where are they?**
A: Rate limiting: Packet Tracer does not support `police`. WLC/Auto-QoS: replaced by a standalone AP and manual DSCP trust/marking, which we could verify. NAT: ⚠️ not verified (answer according to your check). IPS and RFID: dropped from scope. Meanwhile we added things not in the proposal: a full Azure rebuild with real packet captures and a replay tool. (The VLAN count also grew from 8 to 10 by adding the server and firewall-link VLANs.)

**Q80. You said "ping to the portal fails", but INSIDE_ACL allows ping. Which is it?**
A: ⚠️ Check before the viva and give one answer. If ping to the portal fails: "INSIDE_ACL permits HTTP to the portal; the ping permission is for other destinations, so ICMP to the portal is denied, proving the firewall filters by traffic type." If ping succeeds, correct the report.

**Q81. Your Wi-Fi staff laptop cannot reach any clinical system. Isn't that impractical for staff?**
A: In PT, VLAN 80 is shared by guest and staff, so both are isolated (safe default). In Azure we separated Staff and Guest subnets; Staff may reach the DMZ portal and the Internet on 80/443, but nothing else. A real deployment would put trusted staff devices on a separate SSID/VLAN with 802.1X and selective access.

**Q82. What if both core switches fail?**
A: All inter-VLAN routing and gateways stop; departments are isolated. Two cores protect against one failure, not two. Mitigation: separate power feeds/UPS, place cores in different rooms, monitoring via Syslog/SNMP.

**Q83. What if the DHCP-DNS server fails? Or the edge router?**
A: DHCP-DNS: existing leases keep working; new devices and name lookups fail (single point of failure). Edge router: loss of Internet, cloud site and **phones** (CME runs there). Both are single points of failure; future work could add a second server and a backup router/CME.

**Q84. Why didn't the ping fail completely when SW1 was shut? Isn't the ASA connected to SW1 too?**
A: The ASA has links to both cores (Et0/1 to SW1, Et0/3 to SW2), and the server farm switch has uplinks to both cores. With SW1 gone, everything goes through SW2. Fix #1 was bringing up the SW2-to-firewall link, without which this test would fail.

**Q85. Why is the guest phone allowed to ping 203.0.113.1 but not PC-ICU?**
A: Bad premise: department PCs can also reach outward; the policy only blocks **IoT/Wi-Fi → hospital** and **Internet → hospital**. Test 16 shows IoT/guest → Internet works, and test 14 shows PCs → cloud works.

**Q86. Can an IoT device talk to another IoT device in the same VLAN?**
A: Yes. The ACL is on the SVI (Layer 3), so same-VLAN traffic is switched and never filtered. Private VLANs or port ACLs would be needed to stop that.

**Q87. Is your DSCP marking on IoT useful without queuing?**
A: Marking only labels packets. Its effect depends on queues/scheduling under congestion. It prepares the network for prioritisation and helps any downstream device that honours DSCP.

**Q88. Why does the replay screenshot show "web1, web2 behind public LB" and "Tier 2" if you didn't build them?**
A: That screenshot was taken from an earlier version of the page. Tier 2 (nginx portal on two DMZ VMs behind a load balancer) was planned but not built; the final page removed those labels. ⚠️ Retake the screenshot.

**Q89. Your blocked tests show SYN retries "one second apart". Linux backs off exponentially. Explain.**
A: ⚠️ Check the timestamps in test4.csv. If they are 1, 2, 4 s apart, say "the sender retried with increasing gaps, which is TCP's exponential back-off". Don't defend "one second apart" unless the data shows it.

**Q90. How do you know the NSG blocked test 4, and not that the EHR service was down?**
A: Three ways: (1) the same EHR service connected in tests 1 and 3 at the same time; (2) the capture shows SYNs leaving the source and never answered; (3) IP flow verify names Deny-Hospital-Out as the deciding rule.

**Q91. Packet Tracer says ~5 pings lost. Is that realistic?**
A: The number of lost pings is what we observed; the simulator's timing is approximate. Real hardware with default HSRP (10 s hold) and classic STP could lose more; with Rapid PVST+ and tuned HSRP it could be near zero. The literature (Liu) reports under 6 s for HSRP.

**Q92. If OSPF already provides redundancy, why do you need HSRP?**
A: OSPF gives redundancy **between routers**. PCs don't run OSPF; they have one static gateway. HSRP gives redundancy **for that first hop**.

**Q93. Why not just put an ACL on the access switch?**
A: 2960s are Layer 2 switches; their ACL support is limited (port/VLAN ACLs). Filtering between subnets naturally belongs at the Layer 3 boundary, which is the core SVI.

**Q94. Your Azure DMZ has no web server. What does that prove?**
A: Its subnet and NSG (7 rules, including Allow-Web-Internet, Allow-EHR-Out, Allow-LB-Probe) exist and are verified by rule counts, but not tested with traffic. That's stated as a limitation and as future work (Tier 2).

## 8.5 Level 5: Application and scenario questions

**Q95. A new department (Cardiology) opens. What do you change?**
A: PT: create VLAN (e.g. 90), subnet 10.10.90.0/24, SVIs .2/.3 on both cores with HSRP group 90 VIP .1 (SW1 110, preempt), make it passive in OSPF, add a DHCP pool and helper address, add it to the trunks, add an access switch with uplinks to both cores. Update ACL-IOT-ISOLATE/ACL-WIFI-ISOLATE if their deny ranges don't already cover it (a summary like 10.10.0.0/16 would). Azure: new subnet (e.g. 10.0.9.0/24), NSG with the 2 shared rules, add it to Allow-EHR-SQL's source list.

**Q96. A ransomware infection hits a Pharmacy PC. How far can it spread?**
A: PT: it could reach other department PCs and the servers, because department ↔ department traffic is allowed. The IoT, Wi-Fi and DMZ rules do not restrict a department PC. Azure: it can reach only EHR on 1433; Pharmacy → ICU is explicitly blocked. This is the argument for least privilege.

**Q97. The hospital wants guests to have Internet but faster than IoT. How?**
A: Classify and mark guest traffic (e.g. DSCP 0 best effort) above IoT (CS1), and apply a queuing policy on the WAN interface. On real hardware add policing for IoT.

**Q98. How would you monitor this network in production?**
A: Syslog (already central at 10.10.99.12), SNMP for device health, NetFlow for traffic analysis, alerting on HSRP state changes. In Azure: VNet flow logs with Traffic Analytics (planned Tier 2), Azure Monitor, and Azure Firewall logs.

**Q99. How would you make the Azure part highly available?**
A: Use availability zones for VMs, two web servers behind an Azure Load Balancer (planned Tier 2, test 9 was "failover to the second web server"), and zone-redundant services.

**Q100. How would you connect the real hospital to Azure?**
A: Site-to-site IPsec VPN to an Azure VPN Gateway (in a GatewaySubnet), or ExpressRoute (private dedicated link) for higher reliability, with BGP for routing and NSGs/Azure Firewall for policy.

**Q101. How does your design relate to Zero Trust?**
A: Zero Trust means "never trust, always verify; least privilege". Azure's default-deny NSGs and Pharmacy → ICU block are steps toward it. Full Zero Trust also needs identity-based access (802.1X, MFA), encryption everywhere, and continuous monitoring.

**Q102. Any compliance angle?**
A: 📘 Health data is regulated in many countries (for example HIPAA in the US; India's DPDP Act 2023 covers personal data). Segmentation, least privilege, logging and encryption are typical requirements. ⚠️ Your materials do not discuss compliance; mention only as context.

## 8.6 Literature questions

**Q103. Which paper is closest to your work, and how are you different?**
A: Ghosh et al. 2025 (MediNet): VLANs, ACLs, NAT, VoIP, DMZ, OSPF, STP, simulated cloud. We differ by step-by-step failover testing and a real cloud rebuild.

**Q104. Which paper's method did your failover test follow?**
A: Liu et al. 2025: three-layer SME network, HSRP failover under 6 s when the main core switch is powered off.

**Q105. Which paper compared HSRP, VRRP and GLBP?**
A: Mughaid et al. 2026 (secure IoT smart hospital for diabetic care; also penetration testing).

**Q106. What did the IoT papers teach you?**
A: (Uslu, Yadegari, AbdulGhaffar, Al-Joboury, Sallabi) security and device variety are the hardest problems; IoT is the weakest device → isolate it.

**Q107. Why 14 references and not 15?**
A: Two of the collected papers were the same paper (duplicates), so 14.

## 8.7 The Top 25 (if you only have time for these)

Q1, Q2, Q3, Q13, Q16, Q21, Q24, Q26, Q28, Q30, Q31, Q35, Q39, Q42, Q46, Q50, Q52, Q58, Q64, Q68, Q75, Q76, Q79, Q80, Q90.

---

# 9. Limitations and Future Scope

## 9.1 Limitations (state these honestly)

**Packet Tracer build**
1. **No rate limiting for IoT:** `police` is unsupported; IoT is isolated and marked low priority only.
2. **ASA does not log:** Packet Tracer's ASA rejects `logging` commands, so Syslog comes only from the core switch(es) and edge router (SW1 and edge observed).
3. **Simulated VPN:** routed and filtered, not encrypted; no IPsec.
4. **Internet traffic bypasses the ASA:** filtered only by the stateless WAN_IN ACL on the edge router.
5. **Department ↔ department allowed:** a compromised clinical PC could reach other departments.
6. **Shared Wi-Fi VLAN:** guest and staff share VLAN 80 and are treated the same.
7. **Single points of failure remain:** one DHCP-DNS server, one edge router (also the call manager), one ASA, one ISP link, one server-farm switch.
8. **QoS not performance-tested.**
9. **Simulator timing:** failover measured in lost pings, not accurate seconds.
10. **⚠️ Unverified items:** NAT, ACL lines/direction, STP root/mode.

**Azure build**
1. **Scale:** 3 VMs (quota 6 vCPUs, no small SKUs available); 2 NICs each for 6 roles.
2. **Untested rules:** Admin, OPD, Rad-Lab, Staff and DMZ have subnets and NSGs but no VM, so their rules were not tested with traffic.
3. **Test 2** run as ICU → PACS instead of Rad-Lab → PACS.
4. **PACS is a second IP** on the EHR VM, not a separate server.
5. **Simulated services** (`nc`): port-level evidence only.
6. **No Azure Firewall** (cost ~$9-10/day): no central logging or FQDN filtering.
7. **Tier 2 not built:** no web portal/load balancer, no Internet → portal test (test 8) or web failover test (test 9), no VNet flow logs/Traffic Analytics.
8. **Redundancy not tested by us:** handled by the platform.
9. **Animation** shows source, NSG and destination only, not internal Azure hops; it is a replay, not live.
10. **Policies differ** slightly between the two builds.

## 9.2 Challenges faced (good "what did you learn" material)

- Eleven configuration problems in the first Packet Tracer build, three of them serious security holes.
- OSPF instability from peering on every VLAN.
- Designing redundancy end to end (the ASA route to the VIP).
- Azure quota and `SkuNotAvailable` errors across five regions.
- Getting multi-NIC VMs to send from the correct NIC (source routing).
- Temporary Internet access for installs without leaving it open (NAT gateway added then deleted; temporary rule removed).
- Bastion login failure (password reset).
- Run-command output limit of ~4 KB (pcap size integrity check).
- IP flow verify in the portal could not select a secondary IP.
- Cost control on a student subscription.

## 9.3 Improvements (future work from your report, plus natural extensions)

From your report:
1. **Real IPsec site-to-site VPN** instead of the simulated cloud link.
2. **Firewall in the Internet path:** edge router behind the ASA's outside interface.
3. **IoT rate limiting** with policing on real hardware.
4. **Web portal in Azure:** web servers in the DMZ behind a public load balancer; test Internet access and failover.
5. **More VMs in Azure** for Admin, OPD, Radiology and Staff.

From the Azure PDF: complete Tier 2 and run more blocked-path tests (e.g. IoT → ICU).

Natural extensions (📘 suggestions, not claimed):
- Rapid PVST+ and PortFast/BPDU Guard; align STP root with HSRP Active; HSRP load sharing (odd/even VLANs).
- Separate staff and guest Wi-Fi with WPA2/WPA3-Enterprise (802.1X) and a WLC.
- Second DHCP server; backup edge router/CME (SRST).
- Department-to-department restrictions in Packet Tracer to match Azure's least privilege.
- Azure Firewall for central logging and FQDN filtering; Application Security Groups; Microsoft Defender for Cloud.
- SNMP/NetFlow monitoring; IPv6 dual stack.
- Real applications (SQL Server, an MQTT broker, a DICOM server) to test application behaviour.

## 9.4 Real-world applications

- **Hospitals and clinics:** exactly this design: departments, medical IoT isolation, a public portal, cloud backup.
- **Any multi-department campus:** universities, banks, offices (Liu et al.'s SME setting).
- **Healthcare cloud migration:** mapping on-premises ACLs to cloud security groups.
- **Smart buildings and factories:** IoT isolation with least privilege (e.g. sensors allowed one port to one server).
- **Teaching/validation:** the "test what should fail" method and pcap + IP flow verify evidence apply to any network audit.

---

# 10. Revision Notes

## 10.1 The project on one page

- **Problem:** flat hospital network = no isolation, single point of failure, no priority.
- **Goal:** segmented, secure, redundant; prove it with tests.
- **Method:** list departments → write policy → build → test allowed/blocked/failover → fix and retest.
- **Packet Tracer:** collapsed core (2 × 3560), 6 department 2960s + server-farm 2960, 10 VLANs, 802.1Q trunks, PVST+, LACP EtherChannel Po1, SVIs, OSPF (peers on VLAN 99/101 only, departments passive), static routes (DMZ, ASA return via VIP, default), HSRP (110/100, preempt, VIP .1), ASA 5505 (inside 100, DMZ 50, ICMP inspection), DMZ portal 172.16.10.10, ACLs (IOT/WIFI isolate, INSIDE_ACL, DMZ_IN, WAN_IN), DHCP+DNS 10.10.99.11 with helper, Syslog 10.10.99.12, CME on edge (1001/1002), voice VLAN 70, TFTP, DSCP trust + IoT DSCP 8, Wi-Fi AP VLAN 80, simulated Azure site 192.168.10.0/24.
- **PT results:** 24/24 checks; ~5 pings lost when a core switch failed; 11 problems fixed (3 security holes: IoT, DMZ, Internet → EHR).
- **Azure:** vnet-hospital 10.0.0.0/16, Central India, 12 subnets, 10 NSGs, 21 policy rules, default deny (Bastion SSH 100, Deny-All-In 4000), 3 × B2ats_v2 Ubuntu VMs with 2 NICs = 6 roles, nc listeners (1433 EHR, 1883 MQTT, 11112 PACS), Bastion Developer, no public IPs.
- **Azure results:** 7/7 matched (4 connected, 3 timed out), each with nc + pcap + IP flow verify naming the rule.
- **Key lesson:** a network is finished only when tested against what it should refuse and the failures it should survive.

## 10.2 Key concepts in one line each

| Concept | One line |
|---|---|
| VLAN | Logical LAN = separate broadcast domain on shared switches |
| 802.1Q | 4-byte tag with 12-bit VLAN ID on trunk links |
| STP / PVST+ | Blocks redundant L2 paths per VLAN to prevent loops |
| EtherChannel / LACP | Many links = one logical link; IEEE negotiation |
| SVI | Virtual L3 interface per VLAN on a L3 switch |
| OSPF | Link-state, Dijkstra SPF, cost-based, Hellos 10 s/dead 40 s |
| Passive interface | Advertise network, send no Hellos |
| HSRP | Shared virtual IP/MAC; highest priority Active; Hello 3 s/hold 10 s; preempt reclaims |
| ACL | Top-down, first match, implicit deny, in/out |
| ASA | Stateful firewall; security levels 0-100; high → low allowed by default |
| DMZ | Public-facing zone that cannot initiate inward |
| DHCP relay | `ip helper-address` turns broadcast into unicast; giaddr selects pool |
| Voice VLAN | Phone in its own VLAN on the PC's port |
| DSCP | 6-bit priority mark; EF 46 voice, CS1 8 low |
| NSG | Stateful 5-tuple rules; priority 100-4096; lower first; both NSGs on a path checked |
| IP flow verify | Azure tells allow/deny + the rule that decided |
| Silent drop | SYN retries, no reply, timeout |

## 10.3 The 24 Packet Tracer checks at a glance

| # | Check | Result |
|---|---|---|
| 1 | All links up | No red; orange = STP backups |
| 2 | VLAN membership | SW-ICU Fa0/1: VLAN 20 data, 70 voice |
| 3 | Trunks | Gig0/1 forwarding, Gig0/2 blocked backup |
| 4 | EtherChannel | Po1(SU), LACP, both (P) |
| 5 | HSRP | SW1 Active, SW2 Standby, 10 VLANs, preempt |
| 6 | OSPF | FULL on VLAN 99 and 101 |
| 7 | Edge routes | OSPF routes to all departments via both cores |
| 8 | DHCP | PC-ICU 10.10.20.10, gw .1, DNS 10.10.99.11 |
| 9 | VoIP | 1001 calls 1002, rings |
| 10 | Syslog | Entries from SW1 and edge router |
| 11 | QoS trust | `trust dscp` |
| 12 | PCs → servers | Replies |
| 13 | PC → PC | Replies |
| 14 | Clinical → simulated Azure | Replies |
| 15 | DMZ portal (HTTP) | Page loads |
| 16 | IoT/guest → Internet | Replies |
| 17 | IoT → clinical | Unreachable (blocked) |
| 18 | Wi-Fi → clinical | Fails (blocked) |
| 19 | DMZ → inside | Fails (blocked) |
| 20 | Internet → inside | Fails (blocked) |
| 21 | Uplink failure | ~5 lost, then Gig0/2 |
| 22 | One EtherChannel cable | Po1 stays up |
| 23 | Whole SW1 | ~5 lost, SW2 Active all VLANs, DMZ + cloud OK |
| 24 | SW1 recovery | SW1 Active again (preempt) |

## 10.4 The 7 Azure tests at a glance

| # | Flow | Port | Result | Rule |
|---|---|---|---|---|
| 1 | ICU → EHR | 1433 | Connected | Allow-EHR-SQL |
| 2 | ICU → PACS | 11112 | Connected | Allow-PACS-DICOM |
| 3 | Pharmacy → EHR | 1433 | Connected | Allow-EHR-SQL |
| 4 | Guest → EHR | 1433 | Timed out | Deny-Hospital-Out (nsg-guest) |
| 5 | Pharmacy → ICU | 22 | Timed out | Deny-Pharmacy-In (nsg-icu) |
| 6 | IoT → EHR | 1883 | Connected | Allow-IoT-MQTT |
| 7 | IoT → Internet | 443 | Timed out | Deny-Internet-Out (nsg-iot) |

**Memory trick:** "**I**CU **I**CU **P**harmacy" connect (1-3), "**G**uest **P**harmacy" blocked (4-5), "IoT yes to EHR, no to the world" (6-7).

## 10.5 The 11 fixes in one line each

1 SW2-firewall link up · 2 SW1 VLAN 101 IP ≠ VIP · 3 passive department VLANs for OSPF · 4 restart OSPF on edge · 5 CME + phone DHCP option · 6 build DMZ + routes + ICMP inspection · 7 INSIDE_ACL allow HTTP + ping · 8 apply IoT/Wi-Fi ACLs, remove IoT permit · 9 DMZ_IN · 10 WAN_IN · 11 ASA return route → VIP.

**Three security holes found only by blocked-path tests:** IoT → EHR (#8), DMZ → EHR (#9), Internet → EHR (#10).

## 10.6 Numbers to remember

| Number | Meaning |
|---|---|
| 14 | Papers in the literature survey |
| 10 | VLANs (PT); department subnets / NSGs (Azure) |
| 12 | Azure subnets (10 + 2 firewall) |
| 24 | Packet Tracer checks, all passed (11 basic + 9 traffic + 4 failover) |
| ~5 | Pings lost on uplink and on whole-core failure |
| 11 | Problems found and fixed |
| 3 | Security holes found by blocked tests |
| 110 / 100 | HSRP priorities SW1 / SW2 |
| .1 / .2 / .3 | VIP / SW1 / SW2 |
| 100 / 50 | ASA security levels inside / DMZ |
| 8 | DSCP for IoT |
| 1001 / 1002 | Phone extensions Admin / ICU |
| 7 | Azure tests (4 allowed, 3 blocked), all matched |
| 21 | Azure policy rules (41 total incl. shared) |
| 100 / 4000 | Allow-Bastion-SSH / Deny-All-In priorities |
| 6 vCPU, 3 VMs, 6 roles | Azure quota story |
| 1433 / 1883 / 11112 / 22 / 443 | SQL-EHR / MQTT / DICOM-PACS / SSH / HTTPS |
| 3 | Pieces of evidence per Azure test |
| 168.63.129.16 | Azure platform DNS / Bastion source in rule |
| ~$9-10/day | Azure Firewall cost (why dropped) |
| 17:30 UTC | VM auto-shutdown |

## 10.7 Key addresses

| What | Address |
|---|---|
| EHR / DHCP-DNS / PACS-Syslog (PT) | 10.10.99.10 / .11 / .12 |
| PC-ICU (PT, by DHCP) | 10.10.20.10 |
| ASA inside / edge router (VLAN 101) | 10.10.101.253 / 10.10.101.254 |
| DMZ gateway / web portal | 172.16.10.1 / 172.16.10.10 |
| ISP router | 203.0.113.1 (link 203.0.113.0/30) |
| Simulated cloud servers | 192.168.10.10, 192.168.10.20 |
| Azure VNet | 10.0.0.0/16 |
| Azure EHR / PACS | 10.0.10.10 / 10.0.10.11 |
| Azure ICU / Guest (vm-a) | 10.0.2.10 / 10.0.8.10 |
| Azure IoT / Pharmacy (vm-iot) | 10.0.6.10 / 10.0.5.10 |
| Azure firewall subnets | 10.0.0.0/26, 10.0.0.64/26 |

## 10.8 Honest-differences cheat card (say these before they are asked)

1. IoT → EHR: blocked in PT; TCP 1883 only in Azure.
2. Pharmacy → ICU: allowed in PT; blocked in Azure.
3. Internet traffic does not pass through the ASA; WAN_IN on the edge router filters it.
4. The PT cloud "VPN" is simulated; no IPsec.
5. Azure: 3 VMs play 6 roles; services are `nc` listeners.
6. Azure redundancy is the platform's, not tested by us.
7. No Azure Firewall (cost); Tier 2 portal not built.

## 10.9 Last-minute self-test (answer aloud without looking)

1. Name the three needs of a hospital network.
2. What does `.1`, `.2`, `.3` mean in every VLAN?
3. Which switch is Active and why? What happens on recovery?
4. Why are department VLANs passive in OSPF?
5. Which three security holes did testing find?
6. Why must the ASA's return route point to the VIP?
7. What two places check a flow between Azure subnets?
8. Why is Deny-All-In needed when Azure already has a deny rule?
9. How do 3 VMs play 6 roles fairly, and what made it work technically?
10. What does a blocked flow look like in a packet capture, and why capture on the source?
11. Name the two policy differences between the builds.
12. Name five future-work items.

If you can answer all twelve, you are ready.
