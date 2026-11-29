$ErrorActionPreference='Stop'
. "$PSScriptRoot/Start-NorthstarLab.ps1"
function Assert-Lab($Condition,$Name){if(-not $Condition){throw "FAILED: $Name"};Write-Output "PASS: $Name"}
Assert-Lab ($devices.Count -eq 6) 'Inventory objects'
$failed=@($devices | Where-Object {$_.ComplianceState -eq 'noncompliant'})
Assert-Lab ($failed.Count -eq 2) 'Filtering'
$stale=@($devices | Where-Object {$_.LastCheckinDays -ge 7} | Sort-Object LastCheckinDays -Descending)
Assert-Lab ($stale.Count -eq 2 -and $stale[0].DeviceName -eq 'HR-301') 'Numeric sort'
$unencrypted=@($devices | Where-Object {$_.OS -eq 'Windows' -and $_.Encrypted -eq $false})
Assert-Lab ($unencrypted.Count -eq 1 -and $unencrypted[0].DeviceName -eq 'FIN-102') 'Boolean filtering'
$grouped=@($devices | Group-Object ComplianceState)
Assert-Lab ($grouped.Count -eq 3 -and ($grouped | Measure-Object Count -Sum).Sum -eq 6) 'Grouping and denominator'
$all=@(Get-NorthstarInventory)
Assert-Lab ($all.Count -eq 6) 'Offline pagination loop'
$disabled=@($users | Where-Object {$_.AccountEnabled -eq $false})
Assert-Lab ($disabled.Count -eq 1) 'Disabled identity report'
$csv=@($failed | Select-Object DeviceName,ComplianceState | ConvertTo-Csv -NoTypeInformation)
Assert-Lab ($csv.Count -eq 3) 'CSV output'
$plan=Get-NorthstarAccessPlan -UserPrincipalName 'avery@northstar.example' -TargetDepartment Engineering
Assert-Lab ($plan.ApprovalRequired -and $users[0].Department -eq 'Finance') 'Proposed access change without mutation'
Assert-Lab ((Test-NorthstarMarker -Present $false) -eq 1 -and (Test-NorthstarMarker -Present $true) -eq 0) 'Detection return convention'
$obj=Test-NorthstarDiscovery -EncryptionEnabled $true -CheckinDays 3 | ConvertFrom-Json
Assert-Lab ($obj.EncryptionEnabled -eq $true -and $obj.CheckinDays -eq 3) 'Custom discovery JSON types'
