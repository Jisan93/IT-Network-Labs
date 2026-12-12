<#
.SYNOPSIS
    03-Incident-Log-Analyzer.ps1
    Automated Windows 48-Hour Incident, Disk Health & Core Service Escalation Report.
.DESCRIPTION
    Collects System & Application Critical/Error logs from the last 48 hours,
    audits fixed disk capacity thresholds (<15% WARNING), checks essential Windows
    networking/support services, and exports a 2nd-Level Escalation HTML + CSV package.
    Works cleanly without Administrator privileges.
.AUTHOR
    Jisan Ahamed Sharkar (MSc Student, TU Wien)
#>

$Date  = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$Since = (Get-Date).AddHours(-48)
Write-Host "=== Running 48-Hour Windows Incident & Log Analysis ===" -ForegroundColor Cyan

# 1. Disk Capacity Health Check
$Disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
$DiskRows = foreach ($d in $Disks) {
    $freeGB  = [math]::Round($d.FreeSpace / 1GB, 2)
    $totalGB = [math]::Round($d.Size / 1GB, 2)
    $pctFree = if ($d.Size -gt 0) { [math]::Round(($d.FreeSpace / $d.Size) * 100, 1) } else { 0 }
    $badge   = if ($pctFree -lt 10) { "<span class='fail'>CRITICAL (&lt;10% FREE)</span>" }
               elseif ($pctFree -lt 15) { "<span class='warn'>WARNING (&lt;15% FREE)</span>" }
               else { "<span class='pass'>HEALTHY</span>" }
    "<tr><td><b>$($d.DeviceID)</b> ($($d.VolumeName))</td><td>$freeGB GB / $totalGB GB</td><td>$pctFree%</td><td>$badge</td></tr>"
}

# 2. Core IT Support Services Health
$CoreServices = @(
    @{ Name="Dnscache";  Label="DNS Client" },
    @{ Name="Dhcp";      Label="DHCP Client" },
    @{ Name="W32Time";   Label="Windows Time (Kerberos/AD Sync)" },
    @{ Name="WinDefend"; Label="Microsoft Defender Antivirus" },
    @{ Name="Spooler";   Label="Print Spooler" },
    @{ Name="EventLog";  Label="Windows Event Log" }
)
$SvcRows = foreach ($item in $CoreServices) {
    $svc = Get-Service -Name $item.Name -ErrorAction SilentlyContinue
    $st  = if ($svc) { $svc.Status.ToString() } else { "Not Found" }
    $cls = if ($st -eq "Running") { "pass" } else { "warn" }
    "<tr><td><b>$($item.Label)</b> ($($item.Name))</td><td><span class='$cls'>$st</span></td></tr>"
}

# 3. Last 48 Hours System & Application Errors (Level 1=Critical, 2=Error)
$Events = @()
foreach ($log in @("System", "Application")) {
    try {
        $found = Get-WinEvent -FilterHashtable @{
            LogName   = $log
            Level     = 1, 2
            StartTime = $Since
        } -MaxEvents 40 -ErrorAction Stop
        if ($found) { $Events += $found }
    } catch {
        # No events found in last 48h is a good thing!
    }
}

$SortedEvents = $Events | Sort-Object TimeCreated -Descending
$CritCount = ($SortedEvents | Where-Object { $_.Level -eq 1 }).Count
$ErrCount  = ($SortedEvents | Where-Object { $_.Level -eq 2 }).Count

# Export full CSV for 2nd-level escalation
$CsvExport = $SortedEvents | Select-Object TimeCreated, LogName, LevelDisplayName, ProviderName, Id, @{Name="Message";Expression={($_.Message -replace "[\r\n]+"," ")}}
$CsvExport | Export-Csv -Path ".\03_Incident_Events_48h.csv" -NoTypeInformation -Encoding UTF8

# Top 12 Recent Errors for HTML Table
$TopEvents = $CsvExport | Select-Object -First 12
$EventRows = if ($TopEvents.Count -gt 0) {
    foreach ($ev in $TopEvents) {
        $msgShort = if ($ev.Message.Length -gt 115) { $ev.Message.Substring(0, 115) + "..." } else { $ev.Message }
        $msgSafe  = [System.Net.WebUtility]::HtmlEncode($msgShort)
        $cls      = if ($ev.LevelDisplayName -eq "Critical") { "fail" } else { "warn" }
        "<tr><td>$($ev.TimeCreated.ToString('MM-dd HH:mm'))</td><td>$($ev.LogName)</td><td><span class='$cls'>$($ev.LevelDisplayName)</span></td><td>$($ev.ProviderName) (ID: $($ev.Id))</td><td>$msgSafe</td></tr>"
    }
} else {
    "<tr><td colspan='5'><span class='pass'>CLEAN</span> Zero Critical or Error events recorded in the last 48 hours!</td></tr>"
}

$Html = @"
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Windows 48-Hour Incident &amp; Escalation Report</title>
<style>
  body { font-family: Segoe UI, Arial, sans-serif; margin: 28px; background: #f8fafc; color: #1e293b; }
  .card { background: #fff; border: 1px solid #cbd5e1; border-radius: 8px; padding: 24px; max-width: 960px; }
  h1 { color: #1b365d; margin-top: 0; font-size: 20px; border-bottom: 2px solid #1b365d; padding-bottom: 8px; }
  h2 { color: #0d9488; font-size: 15px; margin-top: 20px; }
  .kpi { display: flex; gap: 14px; margin: 12px 0 18px 0; }
  .kpi-box { background: #f1f5f9; border-left: 4px solid #1b365d; padding: 10px 14px; border-radius: 4px; flex: 1; }
  .kpi-num { font-size: 20px; font-weight: bold; color: #1b365d; }
  .kpi-lbl { font-size: 11px; color: #475569; text-transform: uppercase; }
  table { width: 100%; border-collapse: collapse; margin-top: 6px; font-size: 12.5px; }
  th, td { border-bottom: 1px solid #e2e8f0; padding: 7px 8px; text-align: left; vertical-align: top; }
  th { background: #1b365d; color: #fff; }
  .pass { color: #047857; font-weight: bold; background: #d1fae5; padding: 2px 6px; border-radius: 4px; font-size: 10.5px; }
  .warn { color: #b45309; font-weight: bold; background: #fef3c7; padding: 2px 6px; border-radius: 4px; font-size: 10.5px; }
  .fail { color: #b91c1c; font-weight: bold; background: #fee2e2; padding: 2px 6px; border-radius: 4px; font-size: 10.5px; }
  .footer { margin-top: 18px; font-size: 11px; color: #64748b; }
</style>
</head>
<body>
<div class="card">
  <h1>Windows 48-Hour Incident &amp; 2nd-Level Escalation Report</h1>
  <p><b>Generated:</b> $Date &nbsp;|&nbsp; <b>Host:</b> $env:COMPUTERNAME &nbsp;|&nbsp; <b>Engineer:</b> Jisan Ahamed Sharkar</p>

  <div class="kpi">
    <div class="kpi-box"><div class="kpi-num">$CritCount</div><div class="kpi-lbl">Critical Events (48h)</div></div>
    <div class="kpi-box"><div class="kpi-num">$ErrCount</div><div class="kpi-lbl">Error Events (48h)</div></div>
    <div class="kpi-box"><div class="kpi-num">$($Disks.Count)</div><div class="kpi-lbl">Storage Volumes Checked</div></div>
    <div class="kpi-box"><div class="kpi-num">03_Incident_Events_48h.csv</div><div class="kpi-lbl">Full Escalation CSV Log</div></div>
  </div>

  <h2>1. Storage Capacity Threshold Check</h2>
  <table>
    <tr><th>Drive</th><th>Free / Total Space</th><th>% Free</th><th>Health Status</th></tr>
    $($DiskRows -join "`n")
  </table>

  <h2>2. Core Corporate IT Services</h2>
  <table>
    <tr><th>Windows Service</th><th>Status</th></tr>
    $($SvcRows -join "`n")
  </table>

  <h2>3. Top Recent System &amp; Application Errors (Last 48 Hours)</h2>
  <table>
    <tr><th>Time</th><th>Log</th><th>Severity</th><th>Source / Event ID</th><th>Diagnostic Summary</th></tr>
    $($EventRows -join "`n")
  </table>
</div>
</body>
</html>
"@

$Html | Out-File -FilePath ".\03_Incident_Escalation_Report.html" -Encoding UTF8
Write-Host "[OK] Created 03_Incident_Escalation_Report.html and 03_Incident_Events_48h.csv" -ForegroundColor Green
Start-Process ".\03_Incident_Escalation_Report.html"
