# Smart Hospital Network

A Computer Networks course project that designs a small "smart hospital" network and builds it twice:

1. **Cisco Packet Tracer** — a campus network with ten department VLANs (Admin, ICU, OPD, Radiology/Lab, Pharmacy, medical IoT, voice, Wi-Fi, servers, management), two Layer 3 core switches with HSRP and an LACP EtherChannel, OSPF, an ASA firewall with a DMZ web portal, DHCP, DNS, Syslog, VoIP with Cisco CME, QoS (DSCP trust) and a Wi-Fi access point.
2. **Microsoft Azure** — the same design replayed in the cloud with a virtual network, subnets, network security groups and IP flow verify checks.

Both builds were tested against the same set of connectivity and security checks (DHCP, server access, VoIP calls, failover, and isolation of IoT/guest Wi-Fi from clinical systems).

## Repository layout

| Path | Contents |
|------|----------|
| `final/CN_Report_final.pdf` | Final project report |
| `final/main.tex`, `final/images/` | LaTeX source and figures for the final report |
| `final/CN_Report_final_overleaf.zip` | Final report packaged for Overleaf |
| `Smart-Hospital-Network.pptx` | Presentation slides |
| `study-guide/` | Study guide and speaking scripts for the presentation |
| `main.tex`, `images/`, `hospital-report-preview.pdf`, `hospital-report-overleaf.zip` | Earlier draft of the report |
| `TODO-checklist.md` | Working checklist used while finishing the report |

## Building the report

Upload `final/CN_Report_final_overleaf.zip` to Overleaf (New Project > Upload Project) and compile with pdfLaTeX, or run `pdflatex main.tex` inside `final/`.
