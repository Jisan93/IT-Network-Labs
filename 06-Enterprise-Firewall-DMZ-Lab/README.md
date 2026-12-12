# 06 - Enterprise Firewall & DMZ Security Lab (Cisco ASA 5506-X)

## Project Overview
This lab demonstrates the design, implementation, and verification of a three-zone enterprise perimeter security architecture using a **Cisco ASA 5506-X** firewall in Cisco Packet Tracer. It models a standard European/Austrian corporate office setup by isolating internal workstations (`Inside`), public-facing services (`DMZ`), and untrusted external traffic (`Outside`) using security levels, NAT/PAT, and granular Access Control Lists (ACLs).

---

## Network Topology
![Network Topology](Topology.png)

### IP Addressing & Security Zones

| Device | Interface | Security Zone | Security Level | IP Address / Subnet | Default Gateway | Role |
| :--- | :--- | :--- | :---: | :--- | :--- | :--- |
| **CORP-FW01** | `GigabitEthernet1/1` | `outside` | 0 | `203.0.113.1/24` | — | Perimeter Firewall (WAN) |
| **CORP-FW01** | `GigabitEthernet1/2` | `inside` | 100 | `192.168.10.1/24` | — | Corporate LAN Gateway |
| **CORP-FW01** | `GigabitEthernet1/3` | `dmz` | 50 | `172.16.10.1/24` | — | DMZ Server Gateway |
| **ISP-RTR01** | `Gig0/0` / `Gig0/1` | External | — | `203.0.113.2/24` / `8.8.8.1/24` | — | Simulated ISP Router |
| **EXT-PC01** | `FastEthernet0` | External | — | `8.8.8.8/24` | `8.8.8.1` | External Internet User |
| **OFFICE-PC01** | `FastEthernet0` | `inside` | — | `192.168.10.10/24` | `192.168.10.1` | Internal Office Workstation |
| **DMZ-WEB01** | `FastEthernet0` | `dmz` | — | `172.16.10.10/24` | `172.16.10.1` | Public Web Server (HTTP) |

---

## Key Security & Networking Features Implemented

1. **Three-Zone Segmentation:**
   * **Inside (`100`):** Highest trust level for internal corporate users.
   * **DMZ (`50`):** Intermediate trust zone hosting public-facing web services (`DMZ-WEB01`), preventing direct access to the internal LAN if compromised.
   * **Outside (`0`):** Untrusted internet zone.
2. **Dynamic PAT (Port Address Translation):**
   * Configured `INSIDE_NET` (`192.168.10.0/24`) to translate to the `outside` interface IP (`203.0.113.1`), enabling secure outbound internet access for internal employees.
3. **Static NAT (DMZ Publishing):**
   * Mapped the private DMZ web server (`172.16.10.10`) to a dedicated public IP (`203.0.113.10`) so external users can reach the website without exposing internal addressing.
4. **Inbound Access Control (`OUTSIDE_IN` ACL):**
   * Strictly permits **TCP Port 80 (HTTP)** from any external host to `172.16.10.10` (real IP).
   * Explicitly permits **ICMP `echo-reply`** so internal outbound pings succeed while external **ICMP `echo-request`** and unauthorized ports (e.g., **SSH Port 22**) remain blocked by the implicit deny rule.
5. **Stateful Inspection & ICMP Troubleshooting:**
   * Enabled `inspect icmp` under `policy-map global_policy` (`class inspection_default`) and configured `echo-reply` rules on `OUTSIDE_IN` and `DMZ_IN` to allow internal diagnostic pings to both the internet and DMZ without compromising inbound security.

---

## Core ASA Configuration (`CORP-FW01`)

```ios
hostname CORP-FW01

interface GigabitEthernet1/1
 nameif outside
 security-level 0
 ip address 203.0.113.1 255.255.255.0
 no shutdown

interface GigabitEthernet1/2
 nameif inside
 security-level 100
 ip address 192.168.10.1 255.255.255.0
 no shutdown

interface GigabitEthernet1/3
 nameif dmz
 security-level 50
 ip address 172.16.10.1 255.255.255.0
 no shutdown

! Default Route to ISP
route outside 0.0.0.0 0.0.0.0 203.0.113.2 1

! Dynamic PAT for Inside LAN
object network INSIDE_NET
 subnet 192.168.10.0 255.255.255.0
 nat (inside,outside) dynamic interface

! Static NAT for DMZ Web Server
object network DMZ_WEB_SERVER
 host 172.16.10.10
 nat (dmz,outside) static 203.0.113.10

! Inbound Firewall Rules
access-list OUTSIDE_IN extended permit tcp any host 172.16.10.10 eq www
access-list OUTSIDE_IN extended permit icmp any any echo-reply
access-group OUTSIDE_IN in interface outside

access-list DMZ_IN extended permit icmp any any echo-reply
access-group DMZ_IN in interface dmz

! Stateful ICMP Inspection
policy-map global_policy
 class inspection_default
  inspect icmp
```

---

## Verification & Testing

### 1. External Web Access to DMZ (`http://203.0.113.10`)
Verified that `EXT-PC01` (`8.8.8.8`) successfully loads the web page hosted on `DMZ-WEB01` (`172.16.10.10`) via its Static NAT public IP (`203.0.113.10`).

![DMZ Web Access](DMZ-Web_Access.png)

### 2. Firewall ACL Hits & NAT Translations
Verified active ACL hit counters (`show access-list`) and Static NAT translation table (`show xlate`) on `CORP-FW01`.

![ASA Verification](ASA-Verification.png)

### 3. Security Policy Test Matrix

| Source | Destination | Protocol / Port | Expected Result | Actual Result |
| :--- | :--- | :--- | :---: | :---: |
| `EXT-PC01` (`8.8.8.8`) | `203.0.113.10` (DMZ Web) | HTTP (TCP 80) | **Allow** | Pass |
| `EXT-PC01` (`8.8.8.8`) | `203.0.113.10` (DMZ Web) | SSH (TCP 22) | **Drop** | Pass (Blocked) |
| `EXT-PC01` (`8.8.8.8`) | `203.0.113.10` / `192.168.10.10` | ICMP (`echo-request`) | **Drop** | Pass (Timed Out) |
| `OFFICE-PC01` (`192.168.10.10`) | `8.8.8.8` (Internet) | ICMP (`ping`) | **Allow** | Pass (Reply) |
| `OFFICE-PC01` (`192.168.10.10`) | `172.16.10.10` (DMZ Private IP) | ICMP (`ping`) | **Allow** | Pass (Reply) |

---

## Key Takeaways & Real-World Relevance
* **Least-Privilege Perimeter Security:** Exposing only TCP Port 80 to the DMZ while dropping administrative ports (SSH) and unsolicited ICMP scans reduces the attack surface.
* **NAT Hairpinning Awareness:** Internal users access DMZ resources via private IP (`172.16.10.10`) or Split-Horizon DNS in production rather than looping through the public Static NAT IP.
* **Troubleshooting Stateful Firewalls:** Understanding why Cisco ASA drops return ICMP traffic by default—and how to resolve it via `inspect icmp` and `echo-reply` ACLs—is a frequent real-world L2/L3 network support scenario.
