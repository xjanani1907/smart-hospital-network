# To-do checklist (for you only, not part of the report)

## Get it into Overleaf
- [ ] Overleaf > New Project > Upload Project > choose `hospital-report-overleaf.zip`. Compiler: pdfLaTeX.
- [ ] Near the top of `main.tex`, replace `[Faculty name]` with your teacher's name.
- [ ] Check the title page wording: "Amrita Vishwa Vidyapeetham, Bengaluru Campus", "Department of Computer Science and Engineering" and the course name "Computer Networks". I assumed the department from your roll numbers.

## Add 3 screenshots (upload into the `images` folder with exactly these names)
- [ ] `pt-topology.png`: full Packet Tracer topology
- [ ] `pt-failover.png`: PC-ICU `ping -t 10.10.99.10` while Core-Dist-SW1 is shut
- [ ] `azure-ipflow.png`: IP flow verify result in the Azure portal
Each empty box disappears by itself once the file is uploaded.

## Things to check, because I could not check them myself
- [ ] I could not open `godzillathefinal.pkt` directly (the file format is encrypted). The Packet Tracer part is written from the tests you ran with me earlier. Open the file and compare it with the topology figure, the devices table and the VLAN table: device names, VLAN numbers, IP addresses, and the 15 extra PCs/printers.
- [ ] NAT is not in the report, because it was never checked. On Hosp-Edge-RTR run `show running-config | include nat`. If it shows NAT lines, tell me and I will add it.
- [ ] Syslog: we only saw logs from Core-Dist-SW1 and the edge router, so the report says only that. If SW2 logs also show up, tell me.
- [ ] The `packet-replay.html` you uploaded still has the "Azure Firewall (Tier 3)" switch at the top, and the screenshot shows "Tier 1 / Tier 2" labels and "web1, web2 behind public LB". Your Azure report says these were removed. Use the final version of the page for the demo and retake the screenshot, or do not click that switch.
- [ ] References 1, 4 and 6 have no page numbers because the PDFs did not show them clearly. Add them if your teacher is strict. Paper 10 was a scanned PDF, so double-check its citation.
- [ ] `002` and `007` in the zip are the same paper, so the report has 14 references, not 15.

## Be ready to explain in the viva
- [ ] Packet Tracer blocks IoT from the EHR completely, but Azure allows IoT to EHR on port 1883. The "Differences between the two builds" table says this openly.
- [ ] Packet Tracer lets departments ping each other, but Azure blocks Pharmacy to ICU. Also in that table.
- [ ] Internet traffic does not pass through the ASA. It is filtered by the WAN_IN ACL on the edge router.
- [ ] The "VPN" to Azure in Packet Tracer is simulated (no IPsec).
- [ ] Azure: 3 VMs play 6 roles, and the services are simple `nc` listeners.

## Make the slides match the report
- [ ] Remove AWS (it is Azure), WLC, Auto-QoS and "rate-limited IoT".
- [ ] Say "collapsed core/distribution" (2 switches, not 4).

## Before the demo
- [ ] Azure: start the 3 VMs first. IP flow verify only works on running VMs.
- [ ] Packet Tracer: stay in Realtime mode. Do the web portal test before the failover test.
- [ ] Do not save the .pkt or run `write memory` while Core-Dist-SW1 is shut down.
- [ ] Read the report once and reword anything that does not sound like you.
