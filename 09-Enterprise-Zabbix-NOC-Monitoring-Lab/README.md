# Enterprise-Zabbix-NOC-Monitoring-Lab

A containerized **Network Operations Center (NOC)** lab simulating a **17-device multi-site corporate infrastructure** (Vienna HQ + Graz & Linz Branches) monitored end-to-end with **Zabbix 7.0 LTS** using automated network discovery, hybrid Agent/ICMP telemetry, live incident triage, and a real-time NOC topology map.

---

## Architecture Overview

![Enterprise 17-Node Network Topology](01-enterprise-topology.png)

### Infrastructure Inventory (`172.25.0.0/16` — `corp-noc-net`)
| Category | Count | Hostnames | Static IP Range | Monitoring Method |
| :--- | :---: | :--- | :--- | :--- |
| **Production Servers** | **3** | `SRV-APP01`, `SRV-DB01`, `SRV-BACKUP01` | `172.25.10.11` – `.13` | **Zabbix Agent 2** (CPU, Memory, Disk, OS Health) |
| **Edge & Branch Firewalls** | **4** | `FW-HQ-EDGE-01`, `FW-HQ-EDGE-02` *(HA)*<br>`FW-BR-GRAZ-01`, `FW-BR-LINZ-01` | `172.25.20.1` – `.4` | **ICMP Ping** (Availability, Latency, Packet Loss) |
| **Core & Dist Switches** | **4** | `SW-HQ-CORE-01`, `SW-HQ-CORE-02`<br>`SW-HQ-DIST-01`, `SW-HQ-DIST-02` | `172.25.30.1` – `.4` | **ICMP Ping** (Backbone Availability) |
| **Access & Branch Switches** | **6** | `SW-HQ-ACC-FL1` – `FL4`<br>`SW-BR-GRAZ-01`, `SW-BR-LINZ-01` | `172.25.30.5` – `.10` | **ICMP Ping** (Floor & Branch Uptime) |

---

## Key Engineering Highlights

| Area | What I Did |
| :--- | :--- |
| **Deployment** | Automated 17 nodes on Docker (`172.25.0.0/16`) with `deploy-17-nodes.sh` (<300 MB RAM). |
| **Auto-Discovery** | Configured Zabbix ICMP & Agent (`10050`) rules to auto-group and apply templates. |
| **Troubleshooting** | Fixed `zabbix-agent2` crash loop via `ZBX_ACTIVE_ALLOW="false"` and verified with `zabbix_get`. |
| **Incident Triage** | Simulated outage (`FW-BR-GRAZ-01`, `SW-HQ-ACC-FL2`), acknowledged (`INC-201`), and verified auto-recovery. |

---

## Verification & Live NOC Proof

### 1. Containerized 17-Node Enterprise Stack
![Docker 17 Nodes Running](02-docker-17-nodes.png)

### 2. Zabbix Auto-Discovered Hosts (17 Devices — Healthy)
![Zabbix 17 Auto-Discovered Hosts](03-zabbix-17-hosts.png)

### 3. Live Outage, Acknowledgement & Auto-Resolution
![Incident Triage and Auto-Recovery](04-incident-resolved.png)

### 4. Real-Time Server Telemetry (`SRV-APP01` — Zabbix Agent 2)
![Server Live Telemetry Graphs](05-server-live-graphs.png)

### 5. Live NOC Topology Map (Host & Host-Group Status)
![Zabbix Live NOC Topology Map](06-zabbix-live-noc-map.png)

---
