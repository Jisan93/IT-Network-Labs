<#
.SYNOPSIS
    Automated IT Support Workstation & Network Health Checker
.AUTHOR
    Jisan Ahamed Sharkar (TU Wien MSc)
#>

$Date = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$OS   = Get-CimInstance Win32_OperatingSystem
$CS   = Get-CimInstance Win32_ComputerSystem
$CPU  = (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
$Disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

$TotalRAM = [math]::Round($OS.TotalVisibleMemorySize / 1MB, 2)
$FreeRAM  = [math]::Round($OS.FreePhysicalMemory / 1MB, 2)
$UsedRAM  = [math]::Round($TotalRAM - $FreeRAM, 2)
$Uptime   = (Get-Date) - $OS.LastBootUpTime
$DiskFree = [math]::Round($Disk.FreeSpace / 1GB, 2)
$DiskTot  = [math]::Round($Disk.Size / 1GB, 2)

# Active IPv4 Address
$IP = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
    $_.InterfaceAlias -notlike "*Loopback*" -and $_.IPAddress -notlike "169.254.*"
} | Select-Object -First 1 -ExpandProperty IPAddress)

# DNS Resolution Check
$DnsTargets = @("tuwien.ac.at", "strabag.com", "google.com")
$DnsResults = foreach ($domain in $DnsTargets) {
    $res = Resolve-DnsName -Name $domain -Type A -ErrorAction SilentlyContinue | Select-Object -First 1
    [PSCustomObject]@{
        Domain = $domain
        Status = if ($res) { "PASS ($($res.IPAddress))" } else { "FAILED" }
    }
}

# Internet Latency Check (Ping)
$PingObj = Test-Connection -ComputerName 8.8.8.8 -Count 2 -ErrorAction SilentlyContinue | Select-Object -First 1
$Latency = if ($PingObj) {
    if ($null -ne $PingObj.ResponseTime) { "$($PingObj.ResponseTime) ms" } else { "$($PingObj.Latency) ms" }
} else { "Unreachable" }

# Save CSV Summary
$Summary = [PSCustomObject]@{
    Timestamp   = $Date
    Hostname    = $env:COMPUTERNAME
    OS          = $OS.Caption
    UptimeDays  = $Uptime.Days
    CPULoadPct  = "$CPU%"
    RAMUsageGB  = "$UsedRAM / $TotalRAM GB"
    DiskCFreeGB = "$DiskFree / $DiskTot GB"
    ActiveIPv4  = $IP
    Ping8888    = $Latency
}
$Summary | Export-Csv -Path ".\IT_Asset_Summary.csv" -NoTypeInformation -Encoding UTF8

# Build Clean HTML Report
$DnsRows = ($DnsResults | ForEach-Object { "<tr><td>$($_.Domain)</td><td><b>$($_.Status)</b></td></tr>" }) -join "`n"
$Html = @"
<!DOCTYPE html>
<html>
<head>
<title>IT Workstation Health Report</title>
<style>
  body { font-family: Segoe UI, Arial, sans-serif; margin: 30px; background: #f8fafc; color: #1e293b; }
  .card { background: #fff; border: 1px solid #cbd5e1; border-radius: 8px; padding: 22px; max-width: 720px; }
  h1 { color: #1b365d; margin-top: 0; font-size: 20px; border-bottom: 2px solid #1b365d; padding-bottom: 8px; }
  h2 { color: #0d9488; font-size: 15px; margin-top: 20px; }
  table { width: 100%; border-collapse: collapse; margin-top: 8px; font-size: 13px; }
  th, td { border-bottom: 1px solid #e2e8f0; padding: 8px; text-align: left; }
  th { background: #1b365d; color: #fff; }
  .footer { margin-top: 18px; font-size: 11px; color: #64748b; }
</style>
</head>
<body>
<div class="card">
  <h1>Automated IT Support Diagnostic & Asset Report</h1>
  <p><b>Generated:</b> $Date &nbsp;|&nbsp; <b>Engineer:</b> Jisan Ahamed Sharkar</p>
  <h2>1. Workstation System Health</h2>
  <table>
    <tr><th>Metric</th><th>Current Value</th></tr>
    <tr><td>Hostname</td><td>$($Summary.Hostname)</td></tr>
    <tr><td>Operating System</td><td>$($Summary.OS)</td></tr>
    <tr><td>System Uptime</td><td>$($Uptime.Days)d $($Uptime.Hours)h $($Uptime.Minutes)m</td></tr>
    <tr><td>CPU Load / RAM Used</td><td>$($Summary.CPULoadPct) &nbsp;|&nbsp; $($Summary.RAMUsageGB)</td></tr>
    <tr><td>Disk C: Free Space</td><td>$($Summary.DiskCFreeGB)</td></tr>
    <tr><td>Active IPv4 / Ping (8.8.8.8)</td><td>$($Summary.ActiveIPv4) &nbsp;|&nbsp; $($Summary.Ping8888)</td></tr>
  </table>
  <h2>2. DNS Resolution Verification</h2>
  <table>
    <tr><th>Target Domain</th><th>Resolution Status</th></tr>
    $DnsRows
  </table>
</div>
</body>
</html>
"@

$Html | Out-File -FilePath ".\IT_Health_Report.html" -Encoding UTF8
Write-Host "Done! Generated IT_Health_Report.html and IT_Asset_Summary.csv" -ForegroundColor Green
Start-Process ".\IT_Health_Report.html"