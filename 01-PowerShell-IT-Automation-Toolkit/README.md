# PowerShell IT Support & Security Automation Toolkit

A collection of **read-only PowerShell automation scripts** built for L1/L2 IT Support, System Administration, and Security Operations. Each script automates a common enterprise diagnostic task and exports recruiter- and ticket-ready **HTML, CSV, and PDF reports**.

---

## Included Modules & Outputs

| Module | Script | Generated Reports & Exports | Purpose |
| :--- | :--- | :--- | :--- |
| **1. Network & Firewall Security Audit** | `01-Network-Security-Audit.ps1` | `01_Network_Security_Audit.html`, `01_Open_Ports_Audit.csv`, `Network & Firewall Security Audit Report.pdf` | Audits listening TCP/UDP ports, firewall profiles, and network exposure |
| **2. 48-Hour Incident Log Analyzer** | `03-Incident-Log-Analyzer.ps1` | `03_Incident_Escalation_Report.html`, `03_Incident_Events_48h.csv`, `Windows 48-Hour Incident & Escalation Report.pdf` | Extracts critical/error Windows Event Logs from the last 48 hours for L1 → L2 escalation |
| **3. Workstation Health Check & Asset Audit** | `IT-HealthCheck.ps1` | `IT_Health_Report.html`, `IT_Asset_Summary.csv` | Collects CPU, RAM, disk, uptime, and hardware asset inventory data |

---

## How to Run
Open **PowerShell as Administrator**, navigate to this folder, and run any script:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

# Run Network & Firewall Security Audit
.\01-Network-Security-Audit.ps1

# Run 48-Hour Incident Log Analyzer
.\03-Incident-Log-Analyzer.ps1

# Run Workstation Health Check
.\IT-HealthCheck.ps1
