# Enterprise Infrastructure Monitoring & Incident Alerting Lab

## 1. Project Overview
This lab extends my VMware **OPNsense Firewall & DMZ** environment into a centralized **NOC/Infrastructure Monitoring** setup using **Zabbix 7.0 LTS**. The monitoring stack is deployed via **Docker Compose** on an Ubuntu Server VM to track host availability, system health, gateway latency, and DMZ server reachability, complete with live incident detection, acknowledgment, and auto-recovery verification.

### Key Objectives
- Deploy a production-style **Zabbix 7.0 LTS** stack (`Server`, `Web UI`, `MySQL 8.0`, and `Agent 2`) using **Docker Compose**.
- Monitor a multi-zone virtual infrastructure (**LAN Admin/Monitoring**, **OPNsense Firewall**, and **DMZ Web Server**).
- Configure agent-based OS monitoring (`Zabbix Agent 2`) and agentless availability/latency monitoring (`ICMP Ping`).
- Simulate a real-world network outage (`DMZ-WEB01` unreachable), perform L1/L2 incident acknowledgment, restore service, and verify automatic alert resolution.

---

## 2. Lab Architecture & Monitored Inventory

- **Windows Admin Host** → SSH / HTTP (`:80`) via VMware NAT (`192.168.15.131`) → **Ubuntu Monitoring VM (Zabbix 7.0)**
- **Ubuntu Monitoring VM** (`ens33`: `192.168.10.10/24`, `ens37`: `192.168.15.131/24`) → Monitors via `ZBX Agent 2` & `ICMP` → **OPNsense-FW01**
- **OPNsense-FW01** (`WAN em0`: `192.168.15.129/24`, `LAN em1`: `192.168.10.1/24`, `DMZ em2`: `172.16.10.1/24`) → Routes to **DMZ-WEB01** (`eth0`: `172.16.10.10/24`)

| Hostname | Role / Zone | IP Address | Monitoring Method | Key Metrics Tracked |
| :--- | :--- | :--- | :--- | :--- |
| **`Zabbix server`** | Monitoring Server (Ubuntu + Docker) | `127.0.0.1` / `192.168.10.10` | **Zabbix Agent 2** (`:10050`) | CPU utilization, Load average, RAM, Disk, 140+ Linux OS items |
| **`OPNsense-FW01`** | Perimeter Firewall & Gateway | `192.168.10.1` | **ICMP Ping** (Agentless) | Gateway availability, packet loss, response latency (ms) |
| **`DMZ-WEB01`** | Public-Facing DMZ Web Server | `172.16.10.10` | **ICMP Ping** (Agentless) | DMZ reachability, outage detection, auto-recovery |

---

## 3. Zabbix 7.0 LTS Containerized Deployment (Docker Compose)

To avoid host OS package conflicts and mirror modern Linux operations, the Zabbix stack was deployed using **Docker Compose** with persistent MySQL storage and automated health checks:

- **`zabbix-db`** (`mysql:8.0`) — UTF8MB4 database backend with health check (`mysqladmin ping`).
- **`zabbix-server`** (`zabbix/zabbix-server-mysql:alpine-7.0-latest`) — Core polling engine on TCP `10051`.
- **`zabbix-web`** (`zabbix/zabbix-web-nginx-mysql:alpine-7.0-latest`) — Nginx/PHP frontend on TCP `80` (`PHP_TZ: Europe/Vienna`).
- **`zabbix-agent2`** (`zabbix/zabbix-agent2:alpine-7.0-latest`) — Host OS telemetry collector.

![Docker Containers Running](docker-containers-running.png)

---

## 4. Live Monitoring Dashboard & Host Verification

### Global View Dashboard
Verified Zabbix 7.0.32 server health, active host availability, Vienna timezone alignment, and real-time CPU/load metrics:

![Zabbix Global Dashboard](zabbix-global-dashboard.png)

### Monitored Hosts Inventory
All three infrastructure nodes (`Zabbix server`, `OPNsense-FW01`, and `DMZ-WEB01`) configured, enabled, and actively polled:

![Monitored Hosts](monitored-hosts.png)

---

## 5. Real-World Troubleshooting & Incident Simulation

### A. Live Incident Triage (`DMZ-WEB01` Outage)
- **Trigger:** `DMZ-WEB01` (`172.16.10.10`) lost network reachability, triggering a **High** severity alert: `ICMP Ping: Unavailable by ICMP ping`.
- **Action (L1/L2 Workflow):** Acknowledged the active problem in Zabbix with an incident investigation note (`INC-101`), checked the DMZ VM interface state and OPNsense `OPT1 (em2)` routing, and restored the `172.16.10.10/24` interface configuration.
- **Verification:** Confirmed ICMP reachability from the monitoring server and verified that Zabbix automatically transitioned the alert from **PROBLEM** to **RESOLVED** with exact recovery duration.

![Incident Problem and Resolution](incident-problem-resolved.png)

### B. Engineering Challenges Resolved During Build
1. **OS Dependency Conflict → Container Pivot:** Encountered `dpkg` dependency mismatches on an interim Ubuntu release (`26.10`) when installing LTS `.deb` packages; resolved by pivoting to an isolated **Docker Compose** deployment.
2. **Dual-Homed Management Access:** Added a dedicated VMware NAT interface (`ens37: 192.168.15.131`) alongside the isolated LAN interface (`ens33: 192.168.10.10`) to enable secure SSH management and browser access from the Windows host without weakening OPNsense WAN rules.
3. **Firewall Interface Mapping & Loopback Typo:** Corrected swapped `WAN (em0)` / `LAN (em1)` interface assignments on OPNsense and fixed a monitoring target typo (`127.16.10.10` → `172.16.10.10`) that initially masked DMZ reachability status.

---

## 6. Skills Demonstrated
`Zabbix 7.0 LTS` · `Docker & Docker Compose` · `Linux (Ubuntu / Alpine)` · `OPNsense Firewall` · `ICMP & Agent 2 Monitoring` · `Incident Triage & Acknowledgment` · `Multi-Zone Network Troubleshooting`
