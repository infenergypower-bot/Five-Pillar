$ErrorActionPreference='Stop'
. "$PSScriptRoot/Advanced-NorthstarLab.ps1"
function Assert-Lab([bool]$Condition,[string]$Name){if(-not $Condition){throw "FAIL: $Name"};Write-Output "PASS: $Name"}
$r=Read-LabDirectory
Assert-Lab ($r.Records.Count -eq 5 -and $r.Complete) 'Complete inventory across pages'
Assert-Lab (@($r.Trace | Where-Object Status -eq 429).Count -eq 1) 'Throttling handled'
$failed=$false
try{Read-LabDirectory -MaxAttempts 1 | Out-Null}catch{$failed=$true}
Assert-Lab $failed 'Exhausted retry budget fails closed'
$plan=@(New-LabMembershipPlan -Records $r.Records)
Assert-Lab ($plan.Count -eq 1 -and $plan[0].UserId -eq 'U-102') 'Scope and desired-state delta'
$dry=Invoke-LabMembershipPlan -Records $r.Records -Plan $plan -ApprovalId 'CHG-LAB-901' -WhatIf
Assert-Lab ($dry.Audit[0].Status -eq 'PlannedOnly' -and @($dry.Records | Where-Object Id -eq 'U-102')[0].Groups.Count -eq 0) 'WhatIf preserves fixture'
$pending=Invoke-LabMembershipPlan -Records $r.Records -Plan $plan
Assert-Lab ($pending.Audit[0].Status -eq 'AwaitingApproval') 'Approval required'
$applied=Invoke-LabMembershipPlan -Records $r.Records -Plan $plan -ApprovalId 'CHG-LAB-901' -Confirm:$false
Assert-Lab ($applied.Audit[0].Status -eq 'Applied') 'Approved fixture change'
Assert-Lab (@($r.Records | Where-Object Id -eq 'U-102')[0].Groups.Count -eq 0) 'Original input unchanged'
Assert-Lab (@(New-LabMembershipPlan -Records $applied.Records).Count -eq 0) 'Second planning run converges'
$again=Invoke-LabMembershipPlan -Records $applied.Records -Plan $plan -ApprovalId 'CHG-LAB-901' -Confirm:$false
Assert-Lab ($again.Audit[0].Status -eq 'AlreadyPresent') 'Duplicate change avoided'
$bad=Invoke-LabMembershipPlan -Records $r.Records -Plan @([pscustomobject]@{UserId='U-103';Group='Finance';Action='AddMembership'}) -ApprovalId 'CHG-LAB-901' -Confirm:$false
Assert-Lab ($bad.Audit[0].Status -eq 'Rejected') 'Out-of-scope change rejected'
$off=@(Get-LabOffboardPlan -UserId 'U-102' -Records $r.Records)
Assert-Lab (-not $off[4].Ready -and -not $off[5].Ready) 'Custody gates license and asset actions'
Write-Output 'All 12 fixture assertions passed.'
