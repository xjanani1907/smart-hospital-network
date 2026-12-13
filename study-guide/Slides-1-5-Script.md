# Slides 1 to 5: what to say, and why

This is a script you can speak from. Each slide has four parts: what the slide shows, what to say out loud, why we did each thing (with an everyday example ma'am will understand), and a one-line answer if she asks something.

---

## Slide 1: Title

**What it shows:** the project name, "Smart Hospital Network using Cisco Packet Tracer and Microsoft Azure", and the three of us.

**Say this:**
> "Good morning ma'am. Our project is a Smart Hospital Network. We designed one hospital network and built it two times. First we built it in Cisco Packet Tracer, using switches, routers and a firewall, the way a hospital would build it inside its own building. Then we built the same design again in Microsoft Azure, which is a cloud. After that we tested both builds to show they really work."

**Why each part of the title:**
- **Why a hospital?** A hospital network carries life-critical data, so mistakes there have real consequences. That makes it a good case for showing why security and backup matter.
  *Example:* "If a college Wi-Fi goes down, students wait. If a hospital network goes down, a doctor cannot open a patient's allergy record before surgery."
- **Why Packet Tracer?** It lets us build and configure real Cisco devices without buying hardware.
  *Example:* "It is like a flight simulator. Pilots practise there before flying a real plane."
- **Why Azure as well?** Many hospitals now keep their systems in the cloud, so we wanted to show that the same design still works when there are no physical switches.
  *Example:* "It is like moving the hospital from our own building into a rented, managed building. The rooms and the locks still have to be planned, but someone else maintains the walls and the lifts."

**If ma'am asks "Why build it twice?":** "Packet Tracer shows how a hospital builds its own network. Azure shows the same rules working on a real cloud, with real packets as proof."

---

## Slide 2: Abstract

**What it shows:** a summary of the whole project, plus three boxes on the right: **Segmented**, **Secure**, **Redundant**.

**Say this:**
> "A hospital network carries many kinds of traffic at the same time: patient records, scan images, phone calls, readings from medical sensors, and visitors on guest Wi-Fi. Our network gives the hospital three things. It is segmented, which means each department is kept separate. It is secure, which means risky devices are blocked from patient data. And it is redundant, which means if one main switch fails, a backup takes over. In Packet Tracer we used one VLAN per department, two core switches, a firewall with a DMZ, IP phones and Wi-Fi. In Azure we used one virtual network with 12 subnets, 10 security groups and 3 Linux virtual machines. We tested what should work, what should be blocked, and what happens when something breaks."

**Why each thing, with examples:**

| What we did | Why | Example to say |
|---|---|---|
| **Segmented: one VLAN per department** | So one department's problem stays in that department. A virus on a guest phone cannot spread to the ICU. | "A hospital has separate wards with their own doors. A visitor in the canteen cannot walk straight into the ICU. VLANs are those doors for data." |
| **Secure: firewall, ACLs and NSGs** | Something has to check every message and decide if it is allowed. | "Like a security guard at each ward door with a list of who may enter." |
| **Redundant: a backup core switch** | If the main switch dies, doctors must still reach patient records. | "Like a hospital's backup generator. When the power fails, the generator starts and the ICU machines keep running." |
| **DMZ** for the public web portal | The hospital website must be open to the public, but the public must never get inside. | "Like the reception lobby. Anyone can walk in and ask a question, but the lobby has no door into the operating theatre." |
| **VoIP phones and Wi-Fi** | Real hospitals use IP phones and Wi-Fi, so we included them to make it realistic. | "Nurses call the ICU on desk phones, and visitors use guest Wi-Fi. Both use the same network, so both must be planned." |
| **Azure: 12 subnets, 10 NSGs, 3 VMs** | In the cloud there are no switches to configure, so departments become subnets and the guards become security group rules. | "Same wards and the same guards, just in a rented building." |
| **Tested allowed, blocked and failover** | Proof, not just a drawing. | "A fire drill. You don't just install alarms, you test that they ring and the doors open." |

**If ma'am asks "What do you mean by default deny?":** "Everything is blocked unless a rule clearly allows it. It works like a guest list at a wedding: if your name is not on the list, you do not get in."

---

## Slide 3: Introduction and motivation

**What it shows:** the problem. "If everything sits on one flat network, one infected device or one dead switch can affect patient care." Then three needs: **Keep working**, **Keep things apart**, **Important traffic first**.

**Say this:**
> "Why did we do this? Many small networks are flat, which means every device is in one big network and can talk to every other device. In a hospital that is dangerous for three reasons. So a hospital network must do three things."

Then explain each box:

**1. Keep working**
- *What:* if a cable or switch fails, doctors must still reach patient records.
- *Why:* in a hospital, downtime can delay treatment.
- *Example:* "Imagine a doctor in the ICU is about to give a medicine and needs to check the patient's allergies. If one switch breaks at that moment and the whole network stops, the doctor cannot check. That is why we have two core switches. If one dies, the other answers within a few seconds."

**2. Keep things apart**
- *What:* guest Wi-Fi or a cheap IoT sensor must never reach the patient database.
- *Why:* visitor phones and cheap sensors are the easiest devices to hack. If they can reach the patient database, one hacked device puts every patient's data at risk.
- *Example:* "A visitor's phone may already have a virus. On a flat network that virus can reach the computer holding all patient records. It is like letting a visitor walk into the records room just because they entered the hospital gate. So we put guests and IoT devices in their own separate area."

**3. Important traffic first**
- *What:* a voice call or an ICU alert matters more than a file download.
- *Why:* when the network is busy, urgent traffic should not wait behind ordinary traffic.
- *Example:* "On a busy road, the ambulance gets the siren and goes first, and the delivery truck waits. In our network, phone calls are marked high priority and IoT data is marked low priority."

**Close the slide with:**
> "So our goal was to build a network that does all three, and then prove it with tests."

**If ma'am asks "What is a flat network?":** "A network where every device is in one group, like a hospital with no walls and only one door. Anyone can go anywhere, and if that one door jams, nobody can get in or out."

---

## Slide 4: Literature survey (14 papers)

**What it shows:** a table of 14 papers in four groups, and what we took from each group.

**Say this:**
> "Before building, we read 14 research papers so that our design follows proven ideas and doesn't just come from guesswork. We grouped them into four topics."

Go row by row:

**Row 1: Hospital networks in Packet Tracer** (Kumar, Jassim, Ghosh MediNet, Mughaid, Siddique, Sebagabo)
- *What we took:* one VLAN per department, a DMZ, VoIP, and the habit of testing the design.
- *Why it matters:* these researchers had already built hospital networks, so we followed the same proven structure.
- *Example:* "Like a new architect studying the plans of hospitals that are already standing before drawing a new one."
- *Point out:* "MediNet by Ghosh is the closest to our work. The difference is that we tested failover step by step and also rebuilt the design on a real cloud."

**Row 2: Enterprise core design** (Liu et al. 2025)
- *What we took:* the combination VLAN + OSPF + HSRP + ACL, and how to test failover. They switched off the main core switch and measured the recovery.
- *Why it matters:* this gave us both the core design and a way to test it.
- *Example:* "They did the fire drill and timed it, and we copied that method."

**Row 3: IoT in smart hospitals** (Uslu, Yadegari, AbdulGhaffar, Al-Joboury, Sallabi)
- *What we took:* IoT devices are useful but they are the weakest devices on the network, so isolate them.
- *Example:* "A smart temperature sensor is like a vending machine in the corridor. It is useful, but you would never give it the key to the pharmacy."

**Row 4: Security and cloud** (Anwar 2021, Gao 2022)
- *What we took:* use a stateful firewall and default deny. When moving to the cloud, the rules have to be redesigned, because there are no physical firewalls there.
- *Example for stateful:* "A smart security guard remembers who went out, so he lets them back in. A stranger who never went out is stopped."
- *Example for the cloud:* "Gao studied a real hospital that moved to the cloud and had to rethink its security. That is exactly what our Azure part does."

**If ma'am asks "Why 14 and not 15?":** "Two of the papers we collected were the same paper, so we counted it once."

---

## Slide 5: Research gaps

**What it shows:** three things missing in the papers we read, and what our project adds.

**Say this:**
> "While reading these papers we noticed three things that most of them did not do. Our project tries to fill these three gaps."

**Gap 1: Simulation only**
- *What:* most papers stop at Packet Tracer. Very few rebuild the design on a real cloud.
- *Why it is a gap:* a simulator is not the real world. Real systems have real limits.
- *Our answer:* we rebuilt the same hospital in Microsoft Azure on real virtual machines and captured real packets.
- *Example:* "It is like testing a car design only in a video game. We also took it out on a real road."

**Gap 2: Only "it works" tests**
- *What:* papers show that allowed traffic works, but rarely test whether forbidden traffic is really blocked.
- *Why it is a gap:* a network can pass every "it works" test and still have security holes.
- *Our answer:* we also tested every path that should be blocked. This is how we found three real security holes in our first build: an IoT device, the public web server and the Internet could all reach the patient database. We fixed all three.
- *Example:* "Checking that your key opens the door is not enough. You also need to check that a stranger's key does NOT open it."

**Gap 3: Failover not tested**
- *What:* backup is configured, but few papers actually switch a device off to see what happens.
- *Why it is a gap:* a backup that has never been tested might not work when it is needed.
- *Our answer:* we left a non-stop ping running from the ICU computer to the patient records server, then switched off the whole main core switch. About five pings were lost, then everything continued through the backup switch.
- *Example:* "Having a backup generator is not enough. You must switch off the main power once and check that the generator actually starts."

**Close the slide with:**
> "So what our project adds is: the same hospital built in Packet Tracer and in Azure, tested for allowed paths, blocked paths and failover, with real packet captures as proof."

**If ma'am asks "What is a packet capture?":** "It is a recording of the actual messages on the network, like CCTV footage. It shows exactly which messages were sent and whether any reply came back."

---

## Quick memory line for slides 1 to 5

**One hospital, built twice → three needs (keep working, keep apart, important first) → 14 papers taught us how → three gaps (real cloud, blocked tests, failover tests) → our project fills them.**
