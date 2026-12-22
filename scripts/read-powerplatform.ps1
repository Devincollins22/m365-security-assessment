# READ-ONLY. Run in Windows PowerShell 5.1 (powershell.exe), not PowerShell 7. Changes nothing.
# Output: ..\current-values-pp.txt
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.PowerApps.Administration.PowerShell -RequiredVersion 2.0.220
Add-PowerAppsAccount    # sign in with your admin account in the pop-up
$out = Join-Path $PSScriptRoot '..\current-values-pp.txt'
& {
  "Read at: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')"
  "== F10 Power Platform tenant settings"
  $s = Get-TenantSettings
  "disableEnvironmentCreationByNonAdminUsers: $($s.disableEnvironmentCreationByNonAdminUsers)"
  "disableTrialEnvironmentCreationByNonAdminUsers: $($s.disableTrialEnvironmentCreationByNonAdminUsers)"
} *>&1 | Tee-Object -FilePath $out
"Saved to $out"
