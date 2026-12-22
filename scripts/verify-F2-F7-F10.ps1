# READ-ONLY check of F2, F7 and F10. Run in PowerShell 7. Only GET requests. Changes nothing.
# Uses only read permissions already granted (Policy.Read.All, Directory.Read.All): no consent screen expected.
# If a consent screen appears anyway, CANCEL it.
# F10 is read in a Windows PowerShell 5.1 child process (read-powerplatform.ps1, also read-only).
$ErrorActionPreference = 'Stop'
Import-Module "$HOME\Documents\PowerShell\Modules\Microsoft.Graph.Authentication\2.39.0\Microsoft.Graph.Authentication.psd1"
$root = Split-Path $PSScriptRoot -Parent
$logFile = Join-Path $root ("verify-log-{0}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
function Log($m) { $l = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $m; Write-Host $l; Add-Content $logFile $l -Encoding utf8 }
$g = 'https://graph.microsoft.com/v1.0'

Connect-MgGraph -UseDeviceCode -ContextScope Process -NoWelcome -Scopes 'Policy.Read.All','Directory.Read.All'
try {
  $w = (Get-MgContext).Scopes | Where-Object { $_ -match 'ReadWrite' }
  Log "Token write scopes: $(if ($w) { $w -join ', ' } else { 'none' })"

  $f2 = Invoke-MgGraphRequest GET "$g/policies/authenticationMethodsPolicy/authenticationMethodConfigurations/Fido2"
  Log "F2 FIDO2 state = $($f2.state)   (target: enabled)"
  Log "F2 FIDO2 targets = $(($f2.includeTargets | ForEach-Object { "$($_.targetType):$($_.id)" }) -join ', '); selfServiceRegistration = $($f2.isSelfServiceRegistrationAllowed)"

  $sp = (Invoke-MgGraphRequest GET "$g/servicePrincipals?`$filter=appId eq 'c1f33bc0-bdb4-4248-ba9b-096807ddb43e'&`$select=id,displayName,accountEnabled").value
  if (-not $sp) { Log 'F7 third-party storage: service principal NOT present = still allowed   (target: present with accountEnabled False)' }
  else { foreach ($s in $sp) { Log "F7 third-party storage: '$($s.displayName)' accountEnabled = $($s.accountEnabled)   (target: False)" } }
}
catch { Log "READ ERROR: $($_.Exception.Message)" }
finally { Disconnect-MgGraph | Out-Null; Log 'Disconnected from Graph.' }

Log 'F10: reading Power Platform settings in Windows PowerShell 5.1 (sign-in pop-up)...'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'read-powerplatform.ps1')
Get-Content (Join-Path $root 'current-values-pp.txt') | ForEach-Object { Log "F10 $_" }
Log "Target for F10: both True. Log: $logFile"
