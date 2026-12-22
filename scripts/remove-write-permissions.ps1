# Run in PowerShell 7 AFTER the batch. Removes ONLY the write permissions from the
# Microsoft Graph Command Line Tools grant(s). All read permissions (used by Maester) are kept.
# Shows before/after for each grant and asks y/n before changing it. Reads it back after.
$ErrorActionPreference = 'Stop'
Import-Module "$HOME\Documents\PowerShell\Modules\Microsoft.Graph.Authentication\2.39.0\Microsoft.Graph.Authentication.psd1"
$root = Split-Path $PSScriptRoot -Parent
$logFile = Join-Path $root ("remove-perms-log-{0}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
function Log($m) { $l = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $m; Write-Host $l; Add-Content $logFile $l -Encoding utf8 }

$remove = 'Policy.ReadWrite.AuthenticationMethod','Policy.ReadWrite.Authorization',
          'OrgSettings-AppsAndServices.ReadWrite.All','Policy.ReadWrite.DeviceConfiguration',
          'DelegatedPermissionGrant.ReadWrite.All'   # the permission this script itself needs; removed last

# DelegatedPermissionGrant.ReadWrite.All is needed to edit a permission grant. It is removed by this same script.
Connect-MgGraph -UseDeviceCode -ContextScope Process -NoWelcome -Scopes 'DelegatedPermissionGrant.ReadWrite.All','Directory.Read.All'
$g = 'https://graph.microsoft.com/v1.0'
try {
  $me    = Invoke-MgGraphRequest GET "$g/me?`$select=id"
  $cli   = (Invoke-MgGraphRequest GET "$g/servicePrincipals?`$filter=appId eq '14d82eec-204b-4c2f-b7e8-296a70dab67e'&`$select=id").value[0]
  $graph = (Invoke-MgGraphRequest GET "$g/servicePrincipals?`$filter=appId eq '00000003-0000-0000-c000-000000000000'&`$select=id").value[0]
  $grants = (Invoke-MgGraphRequest GET "$g/oauth2PermissionGrants?`$filter=clientId eq '$($cli.id)'").value |
            Where-Object { $_.resourceId -eq $graph.id -and ($_.consentType -eq 'AllPrincipals' -or $_.principalId -eq $me.id) }
  foreach ($gr in $grants) {
    $old = $gr.scope -split ' ' | Where-Object { $_ }
    $hit = $old | Where-Object { $_ -in $remove }
    Log "Grant $($gr.id) [$($gr.consentType)]: $($old.Count) scopes. Write scopes found: $($hit -join ', ')"
    if (-not $hit) { continue }
    $newScope = ($old | Where-Object { $_ -notin $remove }) -join ' '
    if ((Read-Host "Remove [$($hit -join ', ')] from this grant? Type y") -ne 'y') { Log 'Skipped (not confirmed).'; continue }
    Invoke-MgGraphRequest PATCH "$g/oauth2PermissionGrants/$($gr.id)" -Body (@{ scope = $newScope } | ConvertTo-Json) -ContentType 'application/json'
    $back = (Invoke-MgGraphRequest GET "$g/oauth2PermissionGrants/$($gr.id)").scope -split ' ' | Where-Object { $_ }
    $left = $back | Where-Object { $_ -in $remove }
    $lost = $old | Where-Object { $_ -notin $remove -and $_ -notin $back }
    Log "Read back: $($back.Count) scopes. Write scopes left: $(if ($left) { $left -join ', ' } else { 'none' }). Read scopes lost: $(if ($lost) { $lost -join ', ' } else { 'none' })"
  }
  Log 'Done. The token in this window still works until it disconnects below; new sign-ins will not get the removed scopes.'
}
catch { Log "STOPPED: $($_.Exception.Message)" }
finally { Disconnect-MgGraph | Out-Null; Log "Disconnected. Log: $logFile" }
