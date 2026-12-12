# Network Diagnostics & Packet Analysis with Wireshark

A hands-on **Wireshark packet analysis lab** demonstrating real-world L1/L2 IT Support and Network Operations troubleshooting workflows—covering **DNS resolution**, **TCP 3-way handshake / HTTP traffic**, and **ICMP ping latency diagnostics**.

## Project Overview
When users report "the website won't load" or "the network feels slow," packet-level inspection isolates whether the issue lies in DNS, TCP/firewall blocking, or network latency. This lab documents three core diagnostic captures along with a structured PDF report.

### Diagnostic Cases Covered
| Case | Protocol / Focus | Capture File | What It Verifies |
| :--- | :--- | :--- | :--- |
| **01. DNS Resolution** | DNS (UDP/53) | `01_dns_resolution_strabag.png` | Verifies domain-to-IP query/response resolution and DNS server response time |
| **02. TCP Handshake & HTTP** | TCP / HTTP | `02_tcp_handshake_http.png` | Confirms clean `SYN → SYN-ACK → ACK` connection establishment and HTTP request/response flow |
| **03. ICMP Latency & Reachability** | ICMP (Ping) | `03_icmp_ping_latency.png` | Measures round-trip time (RTT), packet loss, and basic Layer 3 reachability |

---

## Repository Structure
- `Jisan_Wireshark_Network_Diagnostic_Report.pdf` — Full diagnostic report with findings and troubleshooting notes
- `01_dns_resolution_strabag.png` — Wireshark capture of DNS query & response
- `02_tcp_handshake_http.png` — Wireshark capture of TCP 3-way handshake & HTTP traffic
- `03_icmp_ping_latency.png` — Wireshark capture of ICMP Echo Request/Reply latency

---

## Packet Capture Previews

### 1. DNS Resolution Analysis
![DNS Resolution Capture](01_dns_resolution_strabag.png)

### 2. TCP 3-Way Handshake & HTTP Flow
![TCP Handshake and HTTP Capture](02_tcp_handshake_http.png)

### 3. ICMP Ping & Latency Check
![ICMP Ping Latency Capture](03_icmp_ping_latency.png)

---

## Full Report
For detailed filter expressions (`dns`, `tcp.flags.syn == 1`, `icmp`), root-cause notes, and L1/L2 escalation takeaways, view the complete PDF report:
[Download / View Jisan_Wireshark_Network_Diagnostic_Report.pdf](./Jisan_Wireshark_Network_Diagnostic_Report.pdf)
