# 07 - OPNsense Enterprise Firewall & DMZ Segmentation Lab (VMware)

## Project Overview
This hands-on lab demonstrates the deployment, configuration, and real-time traffic verification of an open-source enterprise firewall (**OPNsense 26.7**) inside **VMware Workstation**. It models a production corporate network perimeter by isolating internal administration (**LAN**), public-facing services (**DMZ**), and external connectivity (**WAN**) using strict stateful firewall policies and live log monitoring.

---

## Network Topology & Architecture

![OPNsense Firewall & DMZ Lab Topology](Diagram.jpeg)

### IP Addressing & Interface Plan

| Zone / Interface | OPNsense Device | VMware Network | Subnet / IP Address | Connected VM / Role |
| :--- | :--- | :--- | :--- | :--- |
| **WAN** | `em0` | NAT | `192.168.15.129/24` (DHCP) | External Internet Gateway |
| **LAN** | `em1` | LAN Segment (`LAN`) | `192.168.10.1/24` (Static) | `LAN-ADMIN-UBUNTU` (`192.168.10.10/24`) — Firewall Management |
| **DMZ (`opt1`)** | `em2` | LAN Segment (`DMZ`) | `172.16.10.1/24` (Static) | `DMZ-WEB01` (`172.16.10.10/24`) — Isolated DMZ Host |

---

## Key Configurations Implemented

1. **Interface Assignment & 3-Zone Segmentation:**
   * Assigned virtual NICs (`em0` → `WAN`, `em1` → `LAN`, `em2` → `opt1` renamed to **`DMZ`**) with static gateways for internal and DMZ segments.
2. **DMZ Security Policy (Least-Privilege & Anti-Lateral Movement):**
   * **Rule 1 (`DMZ to LAN` — Block + Log):** Explicitly blocks all IPv4 traffic from `DMZ network` (`172.16.10.0/24`) to `LAN network` (`192.168.10.0/24`) with packet logging enabled to prevent lateral movement if a DMZ server is compromised.
   * **Rule 2 (`Allow DMZ to Internet` — Pass):** Permits outbound internet access (`DMZ network` → `any`) after the LAN block rule is evaluated.
3. **Real-Time Traffic & Log Verification:**
   * Confirmed from `DMZ-WEB01` that ICMP traffic to the internal LAN (`192.168.10.10`) results in `100% packet loss` while outbound internet access (`8.8.8.8`) succeeds with `0% packet loss`.
   * Verified active packet filtering (`pf`) in **`Firewall → Log Files → Live View`**, capturing real-time block events (`172.16.10.10 → 192.168.10.10`, Label: `DMZ to LAN`).

---

## Verification & Lab Evidence

### 1. OPNsense System Overview & Management Dashboard (Ubuntu LAN GUI)
Verified system health (`OPNsense 26.7-amd64` / `FreeBSD 15.1`), active gateways, running services, and all three interfaces (`WAN`, `LAN`, `DMZ`) up at `1000baseT <full-duplex>`:

![OPNsense System Overview](opnsense-console.png)
![OPNsense Dashboard via Ubuntu LAN GUI](ubuntu-gui.png)

### 2. Interface Assignments (`WAN`, `LAN`, `DMZ`)
![Interface Assignments](Interfaces-assignments.png)

### 3. DMZ Firewall Rules (Block LAN + Allow Internet)
Rule ordering ensures `DMZ network → LAN network` is blocked and logged before allowing outbound internet traffic:

![DMZ Firewall Rules](DMZ-rules.png)

### 4. End-to-End Connectivity & Isolation Tests (`DMZ-WEB01`)
* **DMZ → LAN Blocked (`ping -c 4 192.168.10.10` → `100% packet loss`):**
![DMZ to LAN Blocked Ping Test](dmz-blocked-ping.png)

* **DMZ → Internet Allowed (`ping -c 3 8.8.8.8` → `0% packet loss`):**
![DMZ to Internet Allowed Ping Test](dmz-internet-ok.png)

### 5. Real-Time Firewall Live View Log Verification
Confirmed real-time **Block** events (`172.16.10.10 → 192.168.10.10`, Label: `DMZ to LAN`) alongside permitted outbound WAN traffic (`8.8.8.8`):

![Firewall Live View Block Log](live-view-block.png)

---

## Real-World Troubleshooting Highlights
* **VMware Network Isolation:** Replaced VMware `Host-only` networking (which conflicted with custom `192.168.10.0/24` routing) with dedicated **VMware LAN Segments** for clean Layer 2 isolation.
* **Service & Interface Diagnostics:** Used OPNsense shell utilities (`ifconfig`, `sockstat -4 -l | grep lighttpd`, `pfctl -s info`) and Ubuntu `nc -zv` port probes to verify HTTPS (`443`) availability and persist static LAN IPv4 addressing.
