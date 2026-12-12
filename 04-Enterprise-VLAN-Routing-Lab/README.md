# Enterprise VLAN Segmentation & Inter-VLAN Routing Lab (Cisco Packet Tracer)

A hands-on **Cisco networking lab** demonstrating **Layer 2 VLAN segmentation**, **802.1Q trunking**, and **Router-on-a-Stick (Inter-VLAN Routing)** between isolated corporate departments (`BRVZ IT` and `HR Dept`).

## Network Topology
![Enterprise VLAN Topology](Topology.png)
![Inter-VLAN Ping Verification (IT to HR)](Inter-VLAN%20Ping%20Verification.png)

![Inter-VLAN Ping Verification (HR to IT)](Ping%20HR%20to%20IT.png)

## Lab Architecture & IP Addressing Plan

| Device / Segment | Interface / VLAN | Subnet / Role | Description |
| :--- | :--- | :--- | :--- |
| **BRVZ-RTR01** (Cisco 2911) | `Gig0/0.10` / `Gig0/0.20` | Default Gateways | Subinterfaces configured with `encapsulation dot1Q` for Inter-VLAN routing |
| **BRVZ-SW01** (Cisco 2960-24TT) | `Fa0/1` | 802.1Q Trunk | Carries tagged traffic for VLAN 10 & VLAN 20 to the router |
| **VLAN 10 — BRVZ IT** | Access Ports | `192.168.10.0/24` | Hosts `IT-WS01` and `IT-WS02` |
| **VLAN 20 — HR Dept** | Access Ports | `192.168.20.0/24` | Hosts `HR-WS01` and `HR-WS02` |

---

## Key Configurations Implemented
- **Switch (`BRVZ-SW01`):**
  - Created `VLAN 10 (BRVZ_IT)` and `VLAN 20 (HR_Dept)`
  - Assigned workstation ports as `switchport mode access` to their respective VLANs
  - Configured uplink `Fa0/1` as `switchport mode trunk`
- **Router (`BRVZ-RTR01`):**
  - Enabled physical interface `Gig0/0` (`no shutdown`)
  - Created subinterfaces `Gig0/0.10` (`encapsulation dot1Q 10`) and `Gig0/0.20` (`encapsulation dot1Q 20`) with respective gateway IPs

---

## Verification & Connectivity Test
Verified end-to-end Inter-VLAN communication via ICMP `ping` from `IT-WS01` (VLAN 10) to `HR-WS01` (VLAN 20):

![Inter-VLAN Ping Verification](inter-vlan-ping.png)

## Repository Files
- `topology.png` — Cisco Packet Tracer network topology diagram
- `inter-vlan-ping.png` — Inter-VLAN connectivity verification screenshot
- `BRVZ-VLAN-Routing-Lab.pkt` — Cisco Packet Tracer lab file *(optional)*
