# Batch 1 (approved 2026-12-22): F1, F4, F5, F6, F8, F9, F11, F12.  Run in PowerShell 7.
# F7 removed by user. F10 is in apply-F10.ps1 (Windows PowerShell 5.1).
# For each fix: check the current value matches rollback.md, save the original JSON, ask y/n,
# apply ONE change, read it back, and confirm nothing else in that object changed.
# Stops at the first error or unexpected value. Always disconnects from Graph at the end.
$ErrorActionPreference = 'Stop'
Import-Module "$HOME\Documents\PowerShell\Modules\Microsoft.Graph.Authentication\2.39.0\Microsoft.Graph.Authentication.psd1"

$root    = Split-Path $PSScriptRoot -Parent
$rbDir   = Join-Path $root 'rollback-json'; New-Item -ItemType Directory -Force $rbDir | Out-Null
$logFile = Join-Path $root ("apply-log-{0}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
function Log($m) { $l = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $m; Write-Host $l; Add-Content $logFile $l -Encoding utf8 }

$g = 'https://graph.microsoft.com'
function Get-G($u) { Invoke-MgGraphRequest -Method GET -Uri "$g/$u" -OutputType PSObject }

# Flatten an object to "path = value" lines, ignoring @odata metadata
function Flat($o, $p = '') {
  $r = [ordered]@{}
  if ($null -eq $o -or $o -is [string] -or $o -is [ValueType]) { $r[$p] = "$o"; return $r }
  if ($o -is [System.Collections.IEnumerable] -and $o -isnot [System.Collections.IDictionary]) {
    $i = 0; foreach ($x in $o) { (Flat $x "$p[$i]").GetEnumerator() | ForEach-Object { $r[$_.Key] = $_.Value }; $i++ }
    if ($i -eq 0) { $r[$p] = '[]' }; return $r
  }
  $props = if ($o -is [System.Collections.IDictionary]) { $o.Keys } else { $o.PSObject.Properties.Name }
  foreach ($k in $props) {
    if ($k -like '*@odata*') { continue }
    if ($o -is [System.Collections.IDictionary]) { $v = $o[$k] } else { $v = $o.$k }
    (Flat $v ($p ? "$p.$k" : $k)).GetEnumerator() | ForEach-Object { $r[$_.Key] = $_.Value }
  }
  return $r
}

function Invoke-Fix {
  param($Id, $Title, $ReadUri, $Path, $Expected, $New, [scriptblock]$Apply)
  Log "---- $Id : $Title"
  $before = Get-G $ReadUri
  $fb = Flat $before
  Log "Current $Path = $($fb[$Path])  (rollback.md says: $Expected)"
  if ("$($fb[$Path])" -ne "$Expected") { throw "$Id STOP: current value '$($fb[$Path])' is not the expected '$Expected'. Nothing changed." }
  $before | ConvertTo-Json -Depth 20 | Set-Content (Join-Path $rbDir "$Id.json") -Encoding utf8
  Log "Saved original object to rollback-json\$Id.json"
  $ans = Read-Host "Apply $Id ($Path : $Expected -> $New)? Type y to apply, anything else to stop"
  if ($ans -ne 'y') { throw "$Id STOP: not confirmed. Nothing changed." }
  & $Apply $before
  Start-Sleep -Seconds 3
  $after = Get-G $ReadUri
  $fa = Flat $after
  Log "Read back $Path = $($fa[$Path])"
  if ("$($fa[$Path])" -ne "$New") { throw "$Id STOP: read-back '$($fa[$Path])' is not '$New'." }
  $diff = @($fb.Keys + $fa.Keys | Sort-Object -Unique | Where-Object { $_ -ne $Path -and "$($fb[$_])" -ne "$($fa[$_])" })
  if ($diff.Count) { $diff | ForEach-Object { Log "UNEXPECTED CHANGE $_ : '$($fb[$_])' -> '$($fa[$_])'" }; throw "$Id STOP: other values changed." }
  Log "$Id OK: $Path $Expected -> $New. No other values changed."
}

# Only the write scopes this batch needs (no Application.ReadWrite.All).
# On a consent screen, leave "Consent on behalf of your organization" UNCHECKED.
Connect-MgGraph -UseDeviceCode -ContextScope Process -NoWelcome -Scopes `
  'Policy.ReadWrite.AuthenticationMethod','Policy.ReadWrite.Authorization','OrgSettings-AppsAndServices.ReadWrite.All','Policy.ReadWrite.DeviceConfiguration'
try {
  Log "Connected. Token scopes: $((Get-MgContext).Scopes -join ', ')"
  $ap  = 'v1.0/policies/authorizationPolicy'
  $tap = 'v1.0/policies/authenticationMethodsPolicy/authenticationMethodConfigurations/TemporaryAccessPass'
  $drp = 'beta/policies/deviceRegistrationPolicy'
  function Put-Drp($obj) {
    $body = @{}; foreach ($p in $obj.PSObject.Properties) { if ($p.Name -notlike '*@odata*') { $body[$p.Name] = $p.Value } }
    Invoke-MgGraphRequest -Method PUT -Uri "$g/$drp" -Body ($body | ConvertTo-Json -Depth 20) -ContentType 'application/json'
  }

  Invoke-Fix F1 'Temporary Access Pass is one-time use' $tap 'isUsableOnce' 'False' 'True' {
    Invoke-MgGraphRequest -Method PATCH -Uri "$g/$tap" -Body (@{ '@odata.type' = '#microsoft.graph.temporaryAccessPassAuthenticationMethodConfiguration'; isUsableOnce = $true } | ConvertTo-Json) -ContentType 'application/json' }

  Invoke-Fix F4 'Block self-service sign-up with email' $ap 'allowedToSignUpEmailBasedSubscriptions' 'True' 'False' {
    Invoke-MgGraphRequest -Method PATCH -Uri "$g/$ap" -Body (@{ allowedToSignUpEmailBasedSubscriptions = $false } | ConvertTo-Json) -ContentType 'application/json' }

  Invoke-Fix F5 'Block joining the tenant by email validation' $ap 'allowEmailVerifiedUsersToJoinOrganization' 'True' 'False' {
    Invoke-MgGraphRequest -Method PATCH -Uri "$g/$ap" -Body (@{ allowEmailVerifiedUsersToJoinOrganization = $false } | ConvertTo-Json) -ContentType 'application/json' }

  Invoke-Fix F6a 'Turn off Office Store access' 'beta/admin/appsAndServices' 'settings.isOfficeStoreEnabled' 'True' 'False' {
    param($b) Invoke-MgGraphRequest -Method PATCH -Uri "$g/beta/admin/appsAndServices" -Body (@{ settings = @{ isOfficeStoreEnabled = $false; isAppAndServicesTrialEnabled = [bool]$b.settings.isAppAndServicesTrialEnabled } } | ConvertTo-Json) -ContentType 'application/json' }

  Invoke-Fix F6b 'Turn off user-started trials' 'beta/admin/appsAndServices' 'settings.isAppAndServicesTrialEnabled' 'True' 'False' {
    param($b) Invoke-MgGraphRequest -Method PATCH -Uri "$g/beta/admin/appsAndServices" -Body (@{ settings = @{ isOfficeStoreEnabled = [bool]$b.settings.isOfficeStoreEnabled; isAppAndServicesTrialEnabled = $false } } | ConvertTo-Json) -ContentType 'application/json' }

  Invoke-Fix F8 'Turn on Entra LAPS tenant switch' $drp 'localAdminPassword.isEnabled' 'False' 'True' {
    param($b) $b.localAdminPassword.isEnabled = $true; Put-Drp $b }

  Invoke-Fix F9 'Max devices per user 50 -> 10' $drp 'userDeviceQuota' '50' '10' {
    param($b) $b.userDeviceQuota = 10; Put-Drp $b }

  Invoke-Fix F11 'Block old MSOnline PowerShell' $ap 'blockMsolPowerShell' 'False' 'True' {
    Invoke-MgGraphRequest -Method PATCH -Uri "$g/$ap" -Body (@{ blockMsolPowerShell = $true } | ConvertTo-Json) -ContentType 'application/json' }

  Invoke-Fix F12 'Users cannot create security groups' $ap 'defaultUserRolePermissions.allowedToCreateSecurityGroups' 'True' 'False' {
    param($b)  # send the whole defaultUserRolePermissions object back, changing only this one value
    $d = @{}; foreach ($p in $b.defaultUserRolePermissions.PSObject.Properties) { $d[$p.Name] = $p.Value }
    $d.allowedToCreateSecurityGroups = $false
    Invoke-MgGraphRequest -Method PATCH -Uri "$g/$ap" -Body (@{ defaultUserRolePermissions = $d } | ConvertTo-Json -Depth 5) -ContentType 'application/json' }

  Log "BATCH COMPLETE: all Graph fixes applied and verified."
}
catch { Log "STOPPED: $($_.Exception.Message)" }
finally {
  Disconnect-MgGraph | Out-Null
  Log "Disconnected from Microsoft Graph. Log: $logFile"
}
