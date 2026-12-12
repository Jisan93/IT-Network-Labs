# M365 Phishing & Email Header Triage Script (Read-Only)
param (
    [string]$HeaderFile = "$PSScriptRoot\sample-phishing-header.txt"
)

if (-not (Test-Path $HeaderFile)) {
    Write-Host "Header file not found: $HeaderFile" -ForegroundColor Red
    exit
}

# Read and unfold multi-line email headers
$Raw = Get-Content -Path $HeaderFile -Raw
$Unfolded = $Raw -replace "\r?\n[ \t]+", " "
$Lines = $Unfolded -split "\r?\n"

function Get-HeaderValue($Name) {
    $Match = $Lines | Where-Object { $_ -match "^$Name\s*:" } | Select-Object -First 1
    if ($Match) { return ($Match -replace "^$Name\s*:\s*", "").Trim() }
    return "Not Found"
}

$From       = Get-HeaderValue "From"
$ReturnPath = Get-HeaderValue "Return-Path"
$ReplyTo    = Get-HeaderValue "Reply-To"
$Subject    = Get-HeaderValue "Subject"
$Auth       = Get-HeaderValue "Authentication-Results"
$OrigIP     = Get-HeaderValue "X-Originating-IP"

# Extract Domains for Spoofing Check
$FromDomain   = if ($From -match "@([\w\.-]+)") { $Matches[1] } else { "Unknown" }
$ReturnDomain = if ($ReturnPath -match "@([\w\.-]+)") { $Matches[1] } else { "Unknown" }
$ReplyDomain  = if ($ReplyTo -match "@([\w\.-]+)") { $Matches[1] } else { "None" }

# Evaluate Checks
$SpfStatus   = if ($Auth -match "spf=(pass|fail|softfail|none)") { $Matches[1].ToUpper() } else { "UNKNOWN" }
$DkimStatus  = if ($Auth -match "dkim=(pass|fail|none)") { $Matches[1].ToUpper() } else { "UNKNOWN" }
$DmarcStatus = if ($Auth -match "dmarc=(pass|fail|none)") { $Matches[1].ToUpper() } else { "UNKNOWN" }

$RiskScore = 0
$Findings = @()

function Add-Finding($Check, $Observed, $Severity, $Notes) {
    $script:Findings += [PSCustomObject]@{
        Check    = $Check
        Observed = $Observed
        Severity = $Severity
        Notes    = $Notes
    }
}

# 1. SPF / DKIM / DMARC
if ($SpfStatus -ne "PASS")   { $RiskScore += 30; Add-Finding "SPF Check"   $SpfStatus   "High" "Sender IP not authorized for domain" } else { Add-Finding "SPF Check" $SpfStatus "Pass" "Authorized sender" }
if ($DkimStatus -ne "PASS")  { $RiskScore += 20; Add-Finding "DKIM Check"  $DkimStatus  "Medium" "Message not cryptographically signed" } else { Add-Finding "DKIM Check" $DkimStatus "Pass" "Valid signature" }
if ($DmarcStatus -ne "PASS") { $RiskScore += 30; Add-Finding "DMARC Check" $DmarcStatus "High" "Domain alignment failed" } else { Add-Finding "DMARC Check" $DmarcStatus "Pass" "Aligned" }

# 2. Domain Mismatches
if ($FromDomain -ne $ReturnDomain) {
    $RiskScore += 20
    Add-Finding "Return-Path Mismatch" "$FromDomain vs $ReturnDomain" "High" "Classic spoofing indicator"
}
if (($ReplyDomain -ne "None") -and ($FromDomain -ne $ReplyDomain)) {
    $RiskScore += 20
    Add-Finding "Reply-To Mismatch" "$FromDomain vs $ReplyDomain" "High" "Replies redirected to external free mail"
}

# 3. Urgency Keywords in Subject
if ($Subject -match "URGENT|Expires|Verify|Suspended|Action Required") {
    $RiskScore += 10
    Add-Finding "Social Engineering" $Subject "Medium" "Urgency language detected"
}

$Verdict = if ($RiskScore -ge 60) { "CRITICAL / LIKELY PHISHING (Escalate & Block)" }
           elseif ($RiskScore -ge 30) { "SUSPICIOUS (Manual Review Required)" }
           else { "LOW RISK" }

Write-Host "`n=== EMAIL HEADER TRIAGE SUMMARY ===" -ForegroundColor Cyan
Write-Host "Subject     : $Subject"
Write-Host "From        : $From"
Write-Host "Origin IP   : $OrigIP"
Write-Host "Risk Score  : $RiskScore / 130" -ForegroundColor Yellow
Write-Host "Verdict     : $Verdict`n" -ForegroundColor Red

$Findings | Format-Table -AutoSize | Out-String -Width 220