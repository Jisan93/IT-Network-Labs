# Enterprise Office Network: Centralized DHCP, Voice/Data VLANs & Relay Lab

A realistic **corporate office networking lab (Cisco Packet Tracer)** simulating how production enterprise offices segment **User Workstations (Data VLAN)**, **VoIP IP Phones (Voice VLAN)**, and **Shared Infrastructure (Centralized DHCP Server & Network Printer)** using **802.1Q Trunking**, **Router-on-a-Stick**, and **Cisco DHCP Relay (`ip helper-address`)**.

## Network Topology
![Enterprise Office Network Topology](Topology.png)

---

## VLAN & IP Addressing Architecture

| Device | Model | Switch Port | VLAN | Assignment | IP Address / Scope |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`OFFICE-RTR01`** | Cisco 2911 | `Gig0/0` ↔ `Fa0/1` | Trunk (10, 20, 30) | Static | `.10.1`, `.20.1`, `.30.1` (Gateways & DHCP Relay) |
| **`OFFICE-SW01`** | Cisco 2960-24TT | — | VLAN 10, 20, 30 | Layer 2 | Access Switch (802.1Q Trunk, Voice VLAN, PortFast) |
| **`IT-PC01`** | Desktop (PC-PT) | `Fa0/2` | VLAN 10 (`Office_Data`) | **DHCP** | `192.168.10.50–99/24` |
| **`STAFF-LP01`** | Laptop (Laptop-PT) | `Fa0/3` | VLAN 10 (`Office_Data`) | **DHCP** | `192.168.10.50–99/24` |
| **`VOIP-PH01`** | Cisco IP Phone 7960 | `Fa0/4` | VLAN 20 (`Office_Voice`) | **DHCP** | `192.168.20.50–99/24` |
| **`DHCP-SRV01`** | Dedicated Server | `Fa0/5` | VLAN 30 (`Servers_Infra`) | **Static** | `192.168.30.10/24` |
| **`NET-PRN01`** | Network Printer | `Fa0/6` | VLAN 30 (`Servers_Infra`) | **Static** | `192.168.30.20/24` |

---

## Real-World Enterprise Practices Demonstrated
- **Voice & Data Segmentation:** Configured `switchport voice vlan 20` on the IP phone port (`Fa0/4`) so VoIP traffic is logically isolated from user data traffic for QoS and security.
- **Centralized DHCP Relay (`ip helper-address`):** Isolated the DHCP server in VLAN 30 (`Servers_Infra`) and configured `ip helper-address 192.168.30.10` on Router subinterfaces `Gig0/0.10` and `Gig0/0.20` to convert client DHCP broadcasts into unicast requests across Layer 3 boundaries.
- **Static Infrastructure Reservations:** Reserved `.1`–`.49` across subnets for gateways, servers, and network printers (`192.168.30.20`), starting dynamic DHCP scopes at `.50` to prevent IP conflicts.
- **STP PortFast:** Enabled `spanning-tree portfast` on edge access ports so desktops, laptops, and IP phones receive DHCP leases immediately upon boot without 30-second STP blocking delays.

---

## Core Configurations Implemented

### 1. Access Switch (`OFFICE-SW01`)
```ios
vlan 10
 name Office_Data
vlan 20
 name Office_Voice
vlan 30
 name Servers_Infra

interface fa0/1
 description Uplink_to_OFFICE-RTR01
 switchport mode trunk

interface range fa0/2 - 3
 switchport mode access
 switchport access vlan 10
 spanning-tree portfast

interface fa0/4
 description Corporate_IP_Phone_Port
 switchport mode access
 switchport access vlan 10
 switchport voice vlan 20
 spanning-tree portfast

interface range fa0/5 - 6
 switchport mode access
 switchport access vlan 30
 spanning-tree portfast
