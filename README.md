# Microsoft 365 Phishing Triage & MFA Containment Lab

A hands-on **Email Header Triage Script (PowerShell)** and **L1/L2 Incident Response Playbook** designed for IT Service Desk, Microsoft 365 Administration, and Junior Security Operations workflows.

## Project Overview
Phishing emails targeting Microsoft 365 credentials and MFA fatigue remain one of the most common entry points in enterprise environments. This lab demonstrates:
1. **Automated Email Header Analysis:** A read-only PowerShell script (`analyze-email-header.ps1`) that parses raw email headers to detect `SPF`, `DKIM`, and `DMARC` failures, domain spoofing (`Return-Path` / `Reply-To` mismatches), and social engineering urgency cues.
2. **M365 Incident Containment Playbook:** A structured L1 → L2 response workflow covering session revocation, MFA reset, malicious inbox rule inspection, and escalation documentation.

---

## Repository Structure
- `analyze-email-header.ps1` — Read-only PowerShell triage script with risk scoring
- `sample-phishing-header.txt` — Synthetic phishing email header ("M365 Password Expiry" lure)
- `header-triage-output.png` — Console output screenshot from the triage run

---

## How to Run
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\analyze-email-header.ps1 -HeaderFile ".\sample-phishing-header.txt"