# Enterprise Infrastructure Monitoring & Incident Alerting Lab (Zabbix 7.0 LTS + Docker + OPNsense)

## 1. Project Overview
This lab extends my VMware **OPNsense Firewall & DMZ** environment into a centralized **NOC/Infrastructure Monitoring** setup using **Zabbix 7.0 LTS**. The monitoring stack is deployed via **Docker Compose** on an Ubuntu Server VM to track host availability, system health, gateway latency, and DMZ server reachability, complete with live incident detection, acknowledgment, and auto-recovery verification.

### Key Objectives
- Deploy a production-style **Zabbix 7.0 LTS** stack (`Server`, `Web UI`, `MySQL 8.0`, and `Agent 2`) using **Docker Compose**.
- Monitor a multi-zone virtual infrastructure (**LAN Admin/Monitoring**, **OPNsense Firewall**, and **DMZ Web Server**).
- Configure agent-based OS monitoring (`Zabbix Agent 2`) and agentless availability/latency monitoring (`ICMP Ping`).
- Simulate a real-world network outage (`DMZ-WEB01` unreachable), perform L1/L2 incident acknowledgment, restore service, and verify automatic alert resolution.

---

## 2. Lab Architecture & Monitored Inventory

```text
[ Windows Admin Host ] ──(SSH / HTTP :80 via NAT 192.168.15.131)──┐
                                                                  ▼
                                               [ Ubuntu Monitoring VM (Zabbix 7.0) ]
                                                  ├── LAN (ens33): 192.168.10.10/24
                                                  └── NAT (ens37): 192.168.15.131/24
                                                                  │
                                                  (Monitoring: ZBX Agent 2 & ICMP)
                                                                  ▼
                                               [ OPNsense-FW01 (Firewall / Gateway) ]
                                                  ├── WAN (em0):  192.168.15.129/24
                                                  ├── LAN (em1):  192.168.10.1/24
                                                  └── DMZ (em2):  172.16.10.1/24
                                                                  │
                                                                  ▼
                                               [ DMZ-WEB01 (Alpine Linux Web Server) ]
                                                  └── DMZ (eth0): 172.16.10.10/24
