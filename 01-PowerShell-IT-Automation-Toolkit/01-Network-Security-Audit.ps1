<#
.SYNOPSIS
    01-Network-Security-Audit.ps1
    Live Endpoint Firewall, Antivirus, Open TCP Port & Gateway Security Auditor.
.DESCRIPTION
    Audits Windows Firewall profiles, Microsoft Defender protection status,
    active listening TCP ports (flagging high-risk services like RDP/SMB/Telnet),
    and default gateway / external network reachability. Works without Admin rights.
.AUTHOR
    Jisan Ahamed Sharkar (MSc Student, TU Wien)
#>

$Date = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Write-Host "=== Running Network & Endpoint Security Audit ===" -ForegroundColor Cyan

# 1. Windows Firewall Profiles
$FwProfiles = Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction
$FwRows = foreach ($fw in $FwProfiles) {
    $badge = if ($fw.Enabled) { "<span class='pass'>ENABLED</span>" } else { "<span class='fail'>DISABLED</span>" }
    "<tr><td><b>$($fw.Name)</b></td><td>$badge</td><td>$($fw.DefaultInboundAction)</td><td>$($fw.DefaultOutboundAction)</td></tr>"
}

# 2. Endpoint Antivirus / Defender Status
$AvStatus = "Not Detected / 3rd-Party AV"
$RtProtect = "Unknown"
$SigAge = "N/A"
try {
    $mp = Get-MpComputerStatus -ErrorAction Stop
    $AvStatus  = if ($mp.AntivirusEnabled) { "<span class='pass'>ACTIVE</span>" } else { "<span class='fail'>INACTIVE</span>" }
    $RtProtect = if ($mp.RealTimeProtectionEnabled) { "<span class='pass'>ENABLED</span>" } else { "<span class='warn'>DISABLED</span>" }
    $SigAge    = "$($mp.AntivirusSignatureAge) day(s) old"
} catch {
    $AvStatus = "<span class='warn'>Managed Externally / Check AV Console</span>"
}

# 3. Active Listening TCP Ports Audit
$RiskyPorts = @{
    21   = "FTP (Unencrypted)"
    22   = "SSH (Remote Shell)"
    23   = "Telnet (CRITICAL - Plaintext)"
    80   = "HTTP (Web)"
    135  = "RPC Endpoint Mapper"
    139  = "NetBIOS Session"
    443  = "HTTPS (Web)"
    445  = "SMB File Sharing"
    3389 = "RDP (Remote Desktop)"
    5985 = "WinRM HTTP"
}

$Listeners = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
    Sort-Object LocalPort -Unique

$AuditPorts = @()
foreach ($conn in $Listeners) {
    $port = [int]$conn.LocalPort
    if ($RiskyPorts.ContainsKey($port)) {
        $procName = "System"
        try {
            $p = Get-Process -Id $conn.OwningProcess -ErrorAction SilentlyContinue
            if ($p) { $procName = $p.ProcessName }
        } catch {}

        $exposure = if ($conn.LocalAddress -eq "0.0.0.0" -or $conn.LocalAddress -eq "::") { "All Interfaces" } else { "Local ($($conn.LocalAddress))" }
        $risk = if ($port -eq 23) { "HIGH" } elseif ($port -in @(445, 3389, 21) -and $exposure -eq "All Interfaces") { "REVIEW" } else { "LOW" }

        $AuditPorts += [PSCustomObject]@{
            Port        = $port
            Service     = $RiskyPorts[$port]
            BindAddress = $exposure
            Process     = $procName
            RiskLevel   = $risk
        }
    }
}

$PortRows = if ($AuditPorts.Count -gt 0) {
    foreach ($ap in $AuditPorts) {
        $cls = if ($ap.RiskLevel -eq "HIGH") { "fail" } elseif ($ap.RiskLevel -eq "REVIEW") { "warn" } else { "pass" }
        "<tr><td><b>$($ap.Port)</b></td><td>$($ap.Service)</td><td>$($ap.BindAddress)</td><td>$($ap.Process)</td><td><span class='$cls'>$($ap.RiskLevel)</span></td></tr>"
    }
} else {
    "<tr><td colspan='5'>No high-profile sensitive ports detected listening externally.</td></tr>"
}

# Export Port Audit CSV
$AuditPorts | Export-Csv -Path ".\01_Open_Ports_Audit.csv" -NoTypeInformation -Encoding UTF8

# 4. Default Gateway & External Reachability
$GwObj = Get-NetRoute -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1
$GatewayIP = if ($GwObj) { $GwObj.NextHop } else { "Not Found" }

$GwPing = if ($GatewayIP -ne "Not Found" -and (Test-Connection -ComputerName $GatewayIP -Count 2 -Quiet)) { "<span class='pass'>REACHABLE</span>" } else { "<span class='warn'>NO ICMP REPLY</span>" }
$ExtPing = if (Test-Connection -ComputerName 1.1.1.1 -Count 2 -Quiet) { "<span class='pass'>ONLINE (1.1.1.1)</span>" } else { "<span class='fail'>OFFLINE</span>" }

# Build HTML Report
$Html = @"
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Network &amp; Firewall Security Audit Report</title>
<style>
  body { font-family: Segoe UI, Arial, sans-serif; margin: 30px; background: #f8fafc; color: #1e293b; }
  .card { background: #fff; border: 1px solid #cbd5e1; border-radius: 8px; padding: 24px; max-width: 820px; }
  h1 { color: #1b365d; margin-top: 0; font-size: 20px; border-bottom: 2px solid #1b365d; padding-bottom: 8px; }
  h2 { color: #0d9488; font-size: 15px; margin-top: 20px; }
  table { width: 100%; border-collapse: collapse; margin-top: 8px; font-size: 13px; }
  th, td { border-bottom: 1px solid #e2e8f0; padding: 8px; text-align: left; }
  th { background: #1b365d; color: #fff; }
  .pass { color: #047857; font-weight: bold; background: #d1fae5; padding: 2px 7px; border-radius: 4px; font-size: 11px; }
  .warn { color: #b45309; font-weight: bold; background: #fef3c7; padding: 2px 7px; border-radius: 4px; font-size: 11px; }
  .fail { color: #b91c1c; font-weight: bold; background: #fee2e2; padding: 2px 7px; border-radius: 4px; font-size: 11px; }
  .footer { margin-top: 18px; font-size: 11px; color: #64748b; }
</style>
</head>
<body>
<div class="card">
  <h1>Endpoint Network &amp; Firewall Security Audit Report</h1>
  <p><b>Audit Timestamp:</b> $Date &nbsp;|&nbsp; <b>Host:</b> $env:COMPUTERNAME &nbsp;|&nbsp; <b>Engineer:</b> Jisan Ahamed Sharkar</p>

  <h2>1. Windows Defender Firewall Profiles</h2>
  <table>
    <tr><th>Profile</th><th>Status</th><th>Default Inbound</th><th>Default Outbound</th></tr>
    $($FwRows -join "`n")
  </table>

  <h2>2. Endpoint Protection &amp; Network Gateway</h2>
  <table>
    <tr><th>Security / Network Control</th><th>Verified Status</th></tr>
    <tr><td>Microsoft Defender Antivirus</td><td>$AvStatus</td></tr>
    <tr><td>Real-Time Threat Protection</td><td>$RtProtect &nbsp; (Signatures: $SigAge)</td></tr>
    <tr><td>Default Gateway ($GatewayIP)</td><td>$GwPing</td></tr>
    <tr><td>External Internet Connectivity</td><td>$ExtPing</td></tr>
    <tr><td>Total Active Listening TCP Ports</td><td><b>$($Listeners.Count)</b> sockets scanned ($($AuditPorts.Count) notable service ports audited below)</td></tr>
  </table>

  <h2>3. Notable Listening TCP Ports &amp; Exposure Check</h2>
  <table>
    <tr><th>Port</th><th>Service</th><th>Bind Scope</th><th>Process</th><th>Risk Rating</th></tr>
    $($PortRows -join "`n")
  </table>
</div>
</body>
</html>
"@

$Html | Out-File -FilePath ".\01_Network_Security_Audit.html" -Encoding UTF8
Write-Host "[OK] Created 01_Network_Security_Audit.html and 01_Open_Ports_Audit.csv" -ForegroundColor Green
Start-Process ".\01_Network_Security_Audit.html"
