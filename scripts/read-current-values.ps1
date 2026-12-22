# READ-ONLY. Run in PowerShell 7. Only GET requests. Changes nothing.
# Output: ..\current-values-graph.txt
$ErrorActionPreference = 'Stop'
Import-Module "$HOME\Documents\PowerShell\Modules\Microsoft.Graph.Authentication\2.39.0\Microsoft.Graph.Authentication.psd1"
"Loaded Microsoft.Graph.Authentication $((Get-Module Microsoft.Graph.Authentication).Version)"

# Read-only scopes (the same kind Maester already uses). Token kept in this window only.
# If a "Permissions requested / consent" screen appears, CANCEL and check the permissions first.
Connect-MgGraph -UseDeviceCode -ContextScope Process -NoWelcome -Scopes `
  'Policy.Read.All','Directory.Read.All','OrgSettings-AppsAndServices.Read.All','Policy.Read.DeviceConfiguration'

$g = 'https://graph.microsoft.com'
$out = Join-Path $PSScriptRoot '..\current-values-graph.txt'
function Get-G($u) { Invoke-MgGraphRequest -Method GET -Uri "$g/$u" }
function Try-Read($label, [scriptblock]$sb) {
  "== $label"
  try { & $sb } catch { "READ ERROR: $($_.Exception.Message)" }
}

& {
  "Read at: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')"
  "Signed in scopes: $((Get-MgContext).Scopes -join ', ')"

  Try-Read 'F1 Temporary Access Pass config' { Get-G 'v1.0/policies/authenticationMethodsPolicy/authenticationMethodConfigurations/TemporaryAccessPass' | ConvertTo-Json -Depth 6 }
  Try-Read 'F2 FIDO2 config' { Get-G 'v1.0/policies/authenticationMethodsPolicy/authenticationMethodConfigurations/Fido2' | ConvertTo-Json -Depth 6 }
  Try-Read 'F3 Report suspicious activity' { (Get-G 'beta/policies/authenticationMethodsPolicy').reportSuspiciousActivitySettings | ConvertTo-Json -Depth 6 }

  Try-Read 'F4 F5 F11 F12 authorizationPolicy' {
    $ap = Get-G 'v1.0/policies/authorizationPolicy'
    "allowedToSignUpEmailBasedSubscriptions: $($ap.allowedToSignUpEmailBasedSubscriptions)"
    "allowEmailVerifiedUsersToJoinOrganization: $($ap.allowEmailVerifiedUsersToJoinOrganization)"
    "blockMsolPowerShell: $($ap.blockMsolPowerShell)"
    "defaultUserRolePermissions.allowedToCreateSecurityGroups: $($ap.defaultUserRolePermissions.allowedToCreateSecurityGroups)"
  }

  Try-Read 'F6 Office Store and trials (beta admin/appsAndServices)' { Get-G 'beta/admin/appsAndServices' | ConvertTo-Json -Depth 6 }

  Try-Read 'F7 Third-party storage service principal (appId c1f33bc0-bdb4-4248-ba9b-096807ddb43e)' {
    $sp = Get-G "v1.0/servicePrincipals?`$filter=appId eq 'c1f33bc0-bdb4-4248-ba9b-096807ddb43e'&`$select=id,displayName,accountEnabled"
    if ($sp.value.Count -eq 0) { 'Service principal not present (third-party storage allowed by default)' } else { $sp.value | ConvertTo-Json }
  }

  Try-Read 'F8 F9 deviceRegistrationPolicy' {
    $dr = Get-G 'beta/policies/deviceRegistrationPolicy'
    "userDeviceQuota: $($dr.userDeviceQuota)"
    "localAdminPassword.isEnabled: $($dr.localAdminPassword.isEnabled)"
  }

  Try-Read 'F9 Devices per user today' {
    foreach ($u in (Get-G "v1.0/users?`$select=id,displayName&`$top=999").value) {
      $n = (Get-G "v1.0/users/$($u.id)/registeredDevices?`$select=id").value.Count
      "$($u.displayName): $n registered devices"
    }
  }
} *>&1 | Tee-Object -FilePath $out

Disconnect-MgGraph | Out-Null
"Saved to $out and disconnected."
