# Northstar offline engineering lab. No credentials, cloud requests, host changes or files written.
# Windows PowerShell 5.1 or PowerShell 7. Run in an ordinary non-admin session.
$devices = @(
  [pscustomobject]@{DeviceName='FIN-101';Department='Finance';OS='Windows';ComplianceState='compliant';Encrypted=$true;LastCheckinDays=1}
  [pscustomobject]@{DeviceName='FIN-102';Department='Finance';OS='Windows';ComplianceState='noncompliant';Encrypted=$false;LastCheckinDays=2}
  [pscustomobject]@{DeviceName='ENG-201';Department='Engineering';OS='Windows';ComplianceState='noncompliant';Encrypted=$true;LastCheckinDays=9}
  [pscustomobject]@{DeviceName='ENG-202';Department='Engineering';OS='macOS';ComplianceState='compliant';Encrypted=$true;LastCheckinDays=1}
  [pscustomobject]@{DeviceName='HR-301';Department='HR';OS='iOS';ComplianceState='unknown';Encrypted=$false;LastCheckinDays=12}
  [pscustomobject]@{DeviceName='OPS-401';Department='Operations';OS='Android';ComplianceState='compliant';Encrypted=$true;LastCheckinDays=0}
)
$users = @(
  [pscustomobject]@{UserPrincipalName='avery@northstar.example';Department='Finance';AccountEnabled=$true}
  [pscustomobject]@{UserPrincipalName='riley@northstar.example';Department='Engineering';AccountEnabled=$true}
  [pscustomobject]@{UserPrincipalName='former@northstar.example';Department='Finance';AccountEnabled=$false}
)
function Get-NorthstarInventoryPage {
  param([ValidateRange(1,3)][int]$Page)
  # Local fixture; never contacts Graph. In the real API, follow the exact nextLink URL.
  [pscustomobject]@{value=@($devices | Select-Object -Skip (($Page-1)*2) -First 2);nextPage=$(if($Page -lt 3){$Page+1}else{$null})}
}
function Get-NorthstarInventory {
  $next=1
  $all = @()
  while ($null -ne $next) {
    $page = Get-NorthstarInventoryPage -Page $next
    $all += $page.value
    $next = $page.nextPage
  }
  $all
}
function Get-NorthstarAccessPlan {
  [CmdletBinding()]
  param([Parameter(Mandatory)][string]$UserPrincipalName,[Parameter(Mandatory)][string]$TargetDepartment)
  $match = @($users | Where-Object {$_.UserPrincipalName -eq $UserPrincipalName})
  if($match.Count -ne 1){throw 'Expected exactly one fictional user.'}
  # This is a proposed change only. Never modifies the source or any directory.
  [pscustomobject]@{User=$match[0].UserPrincipalName;CurrentDepartment=$match[0].Department;ProposedDepartment=$TargetDepartment;ApprovalRequired=$true;Action='Plan only'}
}
function Test-NorthstarMarker {
  param([bool]$Present)
  # Model Intune detection convention without creating a file or exiting your shell.
  if($Present){0}else{1}
}
function Test-NorthstarDiscovery {
  param([bool]$EncryptionEnabled,[int]$CheckinDays)
  [pscustomobject]@{EncryptionEnabled=$EncryptionEnabled;CheckinDays=$CheckinDays} | ConvertTo-Json -Compress
}
