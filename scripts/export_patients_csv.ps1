<#
.SYNOPSIS
    Exports all patients synced to P&O Clinical Studio (Supabase) across all
    clinics and users into a UTF-8 Excel-friendly CSV file.

.DESCRIPTION
    Queries the Supabase PostgREST API using your server-side Secret Key
    (sb_secret_... or legacy service_role JWT), which bypasses Row Level
    Security so platform administrators can export every registered patient
    along with their phone number, location, and issued prosthetics/orthotics.

    SECURITY:
      - NEVER commit your Supabase Secret Key or exported CSV files.
      - This script never hardcodes URLs or keys. Supply them via environment
        variables (SUPABASE_URL, SUPABASE_SECRET_KEY / SUPABASE_SERVICE_ROLE_KEY),
        parameters, or interactive secure prompt.
      - Exported files under exports/ and patients_export_*.csv are gitignored.

.EXAMPLE
    .\scripts\export_patients_csv.ps1

.EXAMPLE
    .\scripts\export_patients_csv.ps1 -SupabaseUrl "https://<ref>.supabase.co" -DeliveredOnly

.EXAMPLE
    $env:SUPABASE_URL = "https://<ref>.supabase.co"
    $env:SUPABASE_SECRET_KEY = "sb_secret_..."
    .\scripts\export_patients_csv.ps1 -OutputPath "exports\all_patients.csv"
#>
[CmdletBinding()]
param(
    [string]$SupabaseUrl = $env:SUPABASE_URL,
    [string]$SecretKey = $(if ($env:SUPABASE_SECRET_KEY) { $env:SUPABASE_SECRET_KEY } else { $env:SUPABASE_SERVICE_ROLE_KEY }),
    [string]$OutputPath = "",
    [switch]$IncludeDeleted,
    [switch]$DeliveredOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Ensure TLS 1.2 on Windows PowerShell 5.1.
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function ConvertTo-PlainTextSecret {
    param([Parameter(Mandatory = $true)][Security.SecureString]$SecureValue)
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureValue)
    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    }
    finally {
        if ($bstr -ne [IntPtr]::Zero) {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
        }
    }
}

function Invoke-SupabasePagedGet {
    param(
        [Parameter(Mandatory = $true)][string]$BaseUrl,
        [Parameter(Mandatory = $true)][string]$PathAndQuery,
        [Parameter(Mandatory = $true)][hashtable]$Headers,
        [int]$PageSize = 1000
    )

    $allRows = New-Object System.Collections.Generic.List[object]
    $offset = 0

    while ($true) {
        $separator = if ($PathAndQuery.Contains("?")) { "&" } else { "?" }
        $uri = "$BaseUrl/rest/v1/$PathAndQuery${separator}limit=$PageSize&offset=$offset"

        try {
            $response = Invoke-RestMethod -Method Get -Uri $uri -Headers $Headers -TimeoutSec 60
        }
        catch {
            $status = ""
            if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
                $status = " (HTTP $([int]$_.Exception.Response.StatusCode))"
            }
            $detail = ""
            if ($_.ErrorDetails -and $_.ErrorDetails.Message) {
                $detail = " - $($_.ErrorDetails.Message)"
            }
            throw "Failed fetching $PathAndQuery$status$detail : $($_.Exception.Message)"
        }

        if ($null -eq $response) {
            break
        }

        $page = @($response)
        if ($page.Count -eq 0) {
            break
        }

        foreach ($row in $page) {
            $allRows.Add($row)
        }

        if ($page.Count -lt $PageSize) {
            break
        }
        $offset += $PageSize
    }

    return ,$allRows.ToArray()
}

function Format-IsoDate {
    param([object]$Value)
    if ($null -eq $Value) { return "" }
    $raw = $Value.ToString().Trim()
    if ([string]::IsNullOrWhiteSpace($raw)) { return "" }
    try {
        return ([DateTimeOffset]::Parse($raw)).ToString("yyyy-MM-dd")
    }
    catch {
        return $raw
    }
}

function Format-PhoneNumber {
    param(
        [object]$Mobile,
        [object]$AltPhone
    )
    $parts = New-Object System.Collections.Generic.List[string]
    if ($null -ne $Mobile -and -not [string]::IsNullOrWhiteSpace($Mobile.ToString())) {
        $parts.Add($Mobile.ToString().Trim())
    }
    if ($null -ne $AltPhone -and -not [string]::IsNullOrWhiteSpace($AltPhone.ToString())) {
        $alt = $AltPhone.ToString().Trim()
        if (-not $parts.Contains($alt)) {
            $parts.Add($alt)
        }
    }
    return ($parts -join " / ")
}

# Prompt for missing connection values without echoing secrets.
if ([string]::IsNullOrWhiteSpace($SupabaseUrl)) {
    $SupabaseUrl = (Read-Host "Supabase Project URL (e.g. https://<ref>.supabase.co)").Trim()
}
$SupabaseUrl = $SupabaseUrl.Trim().TrimEnd("/")

if ([string]::IsNullOrWhiteSpace($SupabaseUrl) -or ($SupabaseUrl -notmatch '^https?://')) {
    throw "A valid Supabase Project URL starting with https:// (or http:// for local tests) is required."
}

if ([string]::IsNullOrWhiteSpace($SecretKey)) {
    $secureInput = Read-Host "Supabase Secret Key (sb_secret_... or service_role JWT)" -AsSecureString
    $SecretKey = ConvertTo-PlainTextSecret -SecureValue $secureInput
}
$SecretKey = $SecretKey.Trim()

if ([string]::IsNullOrWhiteSpace($SecretKey)) {
    throw "A Supabase Secret Key is required to export patients across all clinics/users."
}

# Build safe headers according to Supabase key format.
# Modern sb_secret_ keys are NOT JWTs and must be sent ONLY in apikey (not Bearer).
$headers = @{
    "apikey"     = $SecretKey
    "Accept"     = "application/json"
    "User-Agent" = "po-clinical-studio-export/1.0"
}
if (-not $SecretKey.StartsWith("sb_secret_")) {
    $headers["Authorization"] = "Bearer $SecretKey"
}

$deletedFilter = if ($IncludeDeleted) { "" } else { "&deleted_at=is.null" }

Write-Host "Fetching data from $SupabaseUrl ..." -ForegroundColor Cyan

$patients = Invoke-SupabasePagedGet -BaseUrl $SupabaseUrl -Headers $headers `
    -PathAndQuery "patients?select=id,clinic_id,patient_number,full_name,mobile_number,alt_phone,address,registration_date,deleted_at&order=registration_date.desc$deletedFilter"

$clinics = Invoke-SupabasePagedGet -BaseUrl $SupabaseUrl -Headers $headers `
    -PathAndQuery "clinics?select=id,name,code,address"

$cases = Invoke-SupabasePagedGet -BaseUrl $SupabaseUrl -Headers $headers `
    -PathAndQuery "cases?select=id,patient_id,job_number,domain,anatomical_region,device_id,device_name_snapshot,laterality,status,registration_date,deleted_at&order=registration_date.asc$deletedFilter"

$devices = Invoke-SupabasePagedGet -BaseUrl $SupabaseUrl -Headers $headers `
    -PathAndQuery "devices?select=id,name,code"

$deliveries = Invoke-SupabasePagedGet -BaseUrl $SupabaseUrl -Headers $headers `
    -PathAndQuery "delivery_records?select=id,case_id,delivery_date,device_summary,deleted_at$deletedFilter"

# Index lookups in memory.
$clinicById = @{}
foreach ($clinic in $clinics) {
    if ($null -ne $clinic.id) {
        $clinicById[$clinic.id.ToString()] = $clinic
    }
}

$deviceById = @{}
foreach ($device in $devices) {
    if ($null -ne $device.id) {
        $deviceById[$device.id.ToString()] = $device
    }
}

$deliveryByCaseId = @{}
foreach ($delivery in $deliveries) {
    if ($null -eq $delivery.case_id) { continue }
    $cid = $delivery.case_id.ToString()
    if (-not $deliveryByCaseId.ContainsKey($cid)) {
        $deliveryByCaseId[$cid] = $delivery
    }
    else {
        $prevDate = Format-IsoDate $deliveryByCaseId[$cid].delivery_date
        $currDate = Format-IsoDate $delivery.delivery_date
        if ($currDate -gt $prevDate) {
            $deliveryByCaseId[$cid] = $delivery
        }
    }
}

$casesByPatientId = @{}
foreach ($c in $cases) {
    if ($null -eq $c.patient_id) { continue }
    $pidKey = $c.patient_id.ToString()
    if (-not $casesByPatientId.ContainsKey($pidKey)) {
        $casesByPatientId[$pidKey] = New-Object System.Collections.Generic.List[object]
    }
    $casesByPatientId[$pidKey].Add($c)
}

$prostheticsCount = 0
$orthoticsCount = 0
$rows = New-Object System.Collections.Generic.List[object]

foreach ($p in $patients) {
    $pidKey = if ($null -ne $p.id) { $p.id.ToString() } else { "" }
    $patientCases = if ($casesByPatientId.ContainsKey($pidKey)) {
        $casesByPatientId[$pidKey]
    }
    else {
        @()
    }

    $prostheticLabels = New-Object System.Collections.Generic.List[string]
    $orthoticLabels = New-Object System.Collections.Generic.List[string]
    $includedCaseCount = 0

    foreach ($c in $patientCases) {
        $caseId = if ($null -ne $c.id) { $c.id.ToString() } else { "" }
        $delivery = if ($deliveryByCaseId.ContainsKey($caseId)) { $deliveryByCaseId[$caseId] } else { $null }
        $statusText = if ($null -ne $c.status) { $c.status.ToString().Trim().ToLowerInvariant() } else { "" }
        $isDelivered = ($statusText -eq "delivered") -or ($null -ne $delivery)

        if ($DeliveredOnly -and -not $isDelivered) {
            continue
        }

        $includedCaseCount++

        # Resolve device name with clean fallbacks.
        $deviceName = ""
        if ($null -ne $c.device_name_snapshot -and -not [string]::IsNullOrWhiteSpace($c.device_name_snapshot.ToString())) {
            $deviceName = $c.device_name_snapshot.ToString().Trim()
        }
        elseif ($null -ne $c.device_id -and $deviceById.ContainsKey($c.device_id.ToString())) {
            $dObj = $deviceById[$c.device_id.ToString()]
            if ($null -ne $dObj.name) { $deviceName = $dObj.name.ToString().Trim() }
        }
        elseif ($null -ne $c.anatomical_region -and -not [string]::IsNullOrWhiteSpace($c.anatomical_region.ToString())) {
            $deviceName = $c.anatomical_region.ToString().Trim()
        }
        elseif ($null -ne $c.domain -and -not [string]::IsNullOrWhiteSpace($c.domain.ToString())) {
            $deviceName = $c.domain.ToString().Trim()
        }

        $metaParts = New-Object System.Collections.Generic.List[string]
        if ($null -ne $c.laterality -and -not [string]::IsNullOrWhiteSpace($c.laterality.ToString())) {
            $metaParts.Add($c.laterality.ToString().Trim())
        }
        if (-not [string]::IsNullOrWhiteSpace($statusText)) {
            $metaParts.Add($statusText)
        }

        $detailSuffix = ""
        if ($metaParts.Count -gt 0) {
            $detailSuffix = " ($($metaParts -join ', '))"
        }
        if ($null -ne $delivery) {
            $delivDate = Format-IsoDate $delivery.delivery_date
            if (-not [string]::IsNullOrWhiteSpace($delivDate)) {
                if ($detailSuffix.EndsWith(")")) {
                    $detailSuffix = $detailSuffix.Substring(0, $detailSuffix.Length - 1) + "; delivered $delivDate)"
                }
                else {
                    $detailSuffix = " (delivered $delivDate)"
                }
            }
        }

        $formatted = "$deviceName$detailSuffix".Trim()
        $domainText = if ($null -ne $c.domain) { $c.domain.ToString().Trim().ToLowerInvariant() } else { "" }

        if ($domainText -eq "prosthetics") {
            $prostheticLabels.Add($formatted)
            $prostheticsCount++
        }
        elseif ($domainText -eq "orthotics") {
            $orthoticLabels.Add($formatted)
            $orthoticsCount++
        }
    }

    $clinicName = ""
    if ($null -ne $p.clinic_id -and $clinicById.ContainsKey($p.clinic_id.ToString())) {
        $cl = $clinicById[$p.clinic_id.ToString()]
        if ($null -ne $cl.name) { $clinicName = $cl.name.ToString().Trim() }
    }

    $rows.Add([PSCustomObject]@{
        patient_number     = if ($null -ne $p.patient_number) { $p.patient_number.ToString().Trim() } else { "" }
        patient_name       = if ($null -ne $p.full_name) { $p.full_name.ToString().Trim() } else { "" }
        phone_number       = Format-PhoneNumber -Mobile $p.mobile_number -AltPhone $p.alt_phone
        location           = if ($null -ne $p.address) { ($p.address.ToString() -replace '[\r\n]+', ' ').Trim() } else { "" }
        prosthetics_issued = ($prostheticLabels -join "; ")
        orthotics_issued   = ($orthoticLabels -join "; ")
        total_cases        = $includedCaseCount
        clinic_name        = $clinicName
        registered_at      = Format-IsoDate $p.registration_date
    })
}

# Resolve default output path under exports/ and ensure parent folder exists.
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $timestamp = (Get-Date).ToString("yyyyMMdd_HHmmss")
    $OutputPath = Join-Path "exports" "patients_export_$timestamp.csv"
}
$resolvedParent = Split-Path -Path $OutputPath -Parent
if (-not [string]::IsNullOrWhiteSpace($resolvedParent) -and -not (Test-Path -Path $resolvedParent)) {
    New-Item -ItemType Directory -Path $resolvedParent -Force | Out-Null
}

if ($rows.Count -eq 0) {
    $headerLine = '"patient_number","patient_name","phone_number","location","prosthetics_issued","orthotics_issued","total_cases","clinic_name","registered_at"'
    [System.IO.File]::WriteAllText(
        $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath),
        $headerLine + [Environment]::NewLine,
        (New-Object System.Text.UTF8Encoding($true))
    )
}
else {
    $rows | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
}

$fullOutput = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
Write-Host ""
Write-Host "Export complete!" -ForegroundColor Green
Write-Host "  Patients exported : $($rows.Count)"
Write-Host "  Prosthetic cases  : $prostheticsCount"
Write-Host "  Orthotic cases    : $orthoticsCount"
Write-Host "  File saved to     : $fullOutput"
