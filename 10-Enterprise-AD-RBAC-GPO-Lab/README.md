# Enterprise Active Directory, AGDLP RBAC & Group Policy Lab (Windows Server 2025)

A hands-on **Windows Enterprise Infrastructure & Identity Lab** built in **VMware Workstation Pro**, simulating a Vienna-based SME (**AlpenTech GmbH — `alpentech.local`**). The project demonstrates end-to-end Active Directory Domain Services (AD DS) deployment, **AGDLP Role-Based Access Control (RBAC)**, SMB/NTFS file-share isolation, Group Policy (GPO) workstation hardening, and L1/L2 helpdesk incident troubleshooting.

---

## 1. Lab Architecture & VM Inventory (`192.168.15.0/24` — VMware NAT)

| VM Hostname | Operating System | Static IP | Role & Services |
| :--- | :--- | :--- | :--- |
| **`DC01-AT`** | Windows Server 2025 Standard Eval | `192.168.15.10/24` | Primary Domain Controller (`alpentech.local`), Internal DNS, AD DS, GPO, SMB File Server |
| **`WS01-AT`** | Windows 11 Enterprise Eval | `192.168.15.20/24` | Domain-joined corporate workstation (`AlpenTech → Workstations` OU) for live user & GPO testing |

---

## 2. Core Implementations

### A. Active Directory & AGDLP RBAC Structure
- **OU Hierarchy:** Designed a clean organizational structure under `AlpenTech` separating corporate users, departments, security groups, and `Workstations` for granular GPO delegation.
- **AGDLP Best Practice:** Provisioned corporate user accounts (`a.hofer`, `m.steiner`, etc.) into Department Global Groups (`SG_Dept_HR`, `SG_Dept_Finance`) nested inside Resource Domain Local Groups (`SG_Share_*`) governing strict NTFS permissions on `\\DC01-AT\HR`, `\\DC01-AT\Finance`, and `\\DC01-AT\Public`.

### B. Group Policy Objects (GPOs)
| GPO Name | Linked Scope | Configured Controls |
| :--- | :--- | :--- |
| **`Default Domain Policy`** | Domain (`alpentech.local`) | Account Lockout Threshold enforced at **5 invalid logon attempts** |
| **`GPO-User-DriveMapping`** | Corporate Users OU | Automated network drive mapping with **Item-Level Targeting** (`H:` → `\\DC01-AT\HR` for `SG_Dept_HR`; `F:` → `\\DC01-AT\Finance` for `SG_Dept_Finance`) |
| **`GPO-WS-Hardening`** | `Workstations` OU | Blocks removable USB storage access; enforces **600-second (10-min)** interactive logon inactivity lock |

---

## 3. Real-World Troubleshooting Highlights

1. **Missing Mapped Drive (`F:`) for Finance User (`m.steiner`):**
   - **Symptom:** After unlocking `m.steiner` and logging into `WS01-AT`, `This PC` showed no mapped network drives and `net use` returned an empty list.
   - **Diagnosis:** Verified user authentication (`whoami`), policy refresh (`gpupdate /force`), and direct NTFS permissions (`dir \\DC01-AT\Finance` succeeded), isolating the issue to GPO Drive Maps rather than share permissions.
   - **Resolution:** Inspected `GPO-User-DriveMapping` via `gpmc.msc`, added the missing `F:` Drive Map (`Action: Update`, `Location: \\DC01-AT\Finance`) with `ALPENTECH\SG_Dept_Finance` Item-Level Targeting, refreshed policies, and confirmed `Finance Share (F:)` mounted cleanly without exposing `H:`.
2. **Account Lockout Incident Triage:**
   - Simulated a brute-force / forgotten-password lockout on `m.steiner` (5 failed attempts), audited locked accounts on `DC01-AT` via `Search-ADAccount -LockedOut`, and resolved the ticket using `Unlock-ADAccount -Identity "m.steiner"`.
3. **Windows 11 Lab Deployment (TPM 2.0 Bypass):**
   - Resolved the VMware Windows 11 TPM 2.0 setup block via `Shift + F10` registry overrides (`HKLM\SYSTEM\Setup\LabConfig` — `BypassTPMCheck` & `BypassSecureBootCheck`) to deploy `WS01-AT` cleanly.

---

## 4. Verification & Live Lab Proof

### 1. Active Directory OU Hierarchy & RBAC Security Groups
![Active Directory OU and RBAC Structure](01-ad-ou-rbac-structure.png)

### 2. HR Auto Drive Mapping (`H:`) & Cross-Department RBAC Isolation (`Access Denied`)
![HR Drive Mapping and RBAC Isolation](02-hr-drive-and-rbac-block.png)

### 3. Computer Group Policy Verification
![GPO Workstation Hardening Verification](03-gpo-hardening-verification.png)

### 4. Account Lockout Enforcement & PowerShell Unlock
![Account Lockout and PowerShell Unlock](04-account-lockout-unlock.png)

### 5. Finance User (`m.steiner`) Item-Level Targeted Drive Mapping (`F:` Only)
![Finance Drive Mapping Verification](05-finance-drive-mapping.png)
