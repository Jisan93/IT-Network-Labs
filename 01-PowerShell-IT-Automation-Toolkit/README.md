# Windows Baseline Security Audit Script (PowerShell)

A lightweight, **read-only PowerShell security audit script** designed for Windows 10/11 and Windows Server environments. It checks core endpoint security baselines and exports structured `.txt` and `.csv` reports for IT Support, System Administration, and Security Compliance reviews.

## Project Overview
Maintaining a secure Windows baseline across enterprise workstations is a daily responsibility for IT Support Engineers and System Administrators. This script (`ad-windows-baseline-audit.ps1`) automates routine security checks without modifying any system settings.

### Security Checks Included
| Category | Check Item | Purpose |
| :--- | :--- | :--- |
| **Accounts** | Built-in Guest Account (`SID -501`) | Verifies the built-in Guest account is disabled (language-independent) |
| **Accounts** | Local Administrators Members (`S-1-5-32-544`) | Lists privileged local admin accounts for least-privilege review |
| **Firewall** | Domain, Private & Public Profiles | Confirms Windows Defender Firewall is enabled across all profiles |
| **Network/SMB** | SMBv1 Protocol | Ensures legacy, vulnerable SMBv1 protocol is disabled |
| **Remote Access** | RDP & NLA Status | Verifies RDP status and confirms Network Level Authentication (NLA) is enforced |

---

## Repository Structure
- `ad-windows-baseline-audit.ps1` — Read-only PowerShell baseline audit script
- `audit-output.png` — Sample console & report output from a compliant workstation

---

## How to Run
Open **PowerShell as Administrator** and run:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\ad-windows-baseline-audit.ps1
