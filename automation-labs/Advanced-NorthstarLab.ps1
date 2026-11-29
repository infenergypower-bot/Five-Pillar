# Northstar advanced offline PowerShell engineering lab
# No network, modules, real credentials, registry, disk writes, or tenant changes.
# Dot-source in an ordinary PowerShell session only if your policy permits.
function New-LabDirectory {
    @(
        [pscustomobject]@{Id='U-101';Department='Finance';Enabled=$true;Groups=@('Finance');Approved=$true}
        [pscustomobject]@{Id='U-102';Department='Finance';Enabled=$true;Groups=@();Approved=$true}
        [pscustomobject]@{Id='U-103';Department='HR';Enabled=$true;Groups=@('HR');Approved=$false}
        [pscustomobject]@{Id='U-104';Department='Finance';Enabled=$false;Groups=@();Approved=$true}
        [pscustomobject]@{Id='U-105';Department='Engineering';Enabled=$true;Groups=@('Engineering');Approved=$false}
    )
}
function Get-LabPage {
    param([Parameter(Mandatory)][int]$Page,[Parameter(Mandatory)][hashtable]$Context)
    # Simulates a transient throttle on page 2. Never contacts Graph.
    if ($Page -lt 1 -or $Page -gt 3) { throw 'Unsupported fictional page' }
    if ($Page -eq 2 -and -not $Context.ThrottleSeen) {
        $Context.ThrottleSeen=$true
        return [pscustomobject]@{Status=429;RetryAfter=2;Value=@();Next=$Page}
    }
    $all=@(New-LabDirectory)
    [pscustomobject]@{Status=200;RetryAfter=0;Value=@($all | Select-Object -Skip (($Page-1)*2) -First 2);Next=$(if($Page -lt 3){$Page+1}else{$null})}
}
function Read-LabDirectory {
    [CmdletBinding()]
    param([ValidateRange(1,5)][int]$MaxAttempts=3)
    $context=@{ThrottleSeen=$false}
    $page=1
    $records=@()
    $trace=@()
    while ($null -ne $page) {
        $attempt=0
        do {
            $attempt++
            $response=Get-LabPage -Page $page -Context $context
            $trace += [pscustomobject]@{Page=$page;Attempt=$attempt;Status=$response.Status;VirtualRetrySeconds=$response.RetryAfter}
            if($response.Status -eq 429 -and $attempt -ge $MaxAttempts){throw 'Retry budget exhausted; stop before changes.'}
            # Real Graph: honor Retry-After before retrying. Here time is virtual; no sleep.
        } while ($response.Status -eq 429)
        if($response.Status -ne 200){throw 'Unexpected response; stop before changes.'}
        $records += @($response.Value)
        $page=$response.Next
    }
    [pscustomobject]@{Records=$records;Trace=$trace;Complete=$true}
}
function New-LabMembershipPlan {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object[]]$Records,[ValidateSet('Finance')][string]$Department='Finance')
    foreach($u in $Records) {
        if(-not $u.Approved -or -not $u.Enabled -or $u.Department -ne $Department){continue}
        if($u.Groups -contains $Department){continue}
        [pscustomobject]@{UserId=$u.Id;Group=$Department;Action='AddMembership';ApprovalRequired=$true}
    }
}
function Invoke-LabMembershipPlan {
    [CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='Medium')]
    param([Parameter(Mandatory)][object[]]$Records,[AllowEmptyCollection()][object[]]$Plan=@(),[string]$ApprovalId)
    # All changes are to copied fictional records. Approval gate is separate from WhatIf.
    $result=@(foreach($u in $Records){[pscustomobject]@{Id=$u.Id;Department=$u.Department;Enabled=$u.Enabled;Groups=@($u.Groups);Approved=$u.Approved}})
    $audit=@()
    foreach($item in $Plan){
        $target=@($result | Where-Object {$_.Id -eq $item.UserId})
        try {
            if($target.Count -ne 1 -or -not $target[0].Approved -or -not $target[0].Enabled -or $target[0].Department -ne 'Finance' -or $item.Group -ne 'Finance' -or $item.Action -ne 'AddMembership'){throw 'Target outside approved fixture boundary'}
            if($target[0].Groups -contains $item.Group){$status='AlreadyPresent'}
            elseif($ApprovalId -ne 'CHG-LAB-901'){$status='AwaitingApproval'}
            elseif($PSCmdlet.ShouldProcess($item.UserId,'Add fictional Finance membership')){$target[0].Groups=@($target[0].Groups)+$item.Group;$status='Applied'}
            else{$status='PlannedOnly'}
        } catch {$status='Rejected';$message=$_.Exception.Message}
        $audit += [pscustomobject]@{UserId=$item.UserId;Group=$item.Group;Status=$status;Approval=$ApprovalId}
    }
    [pscustomobject]@{Records=$result;Audit=$audit}
}
function Get-LabOffboardPlan {
    param([Parameter(Mandatory)][string]$UserId,[Parameter(Mandatory)][object[]]$Records,[bool]$CustodyApproved=$false)
    $u=@($Records | Where-Object {$_.Id -eq $UserId})
    if($u.Count -ne 1 -or -not $u[0].Approved){throw 'User is outside approved fictional scope'}
    # Return intended sequence, never performs deletion or live operations.
    @(
        [pscustomobject]@{Order=1;Action='Block sign-in';Ready=$true}
        [pscustomobject]@{Order=2;Action='Revoke supported sessions';Ready=$true}
        [pscustomobject]@{Order=3;Action='Review and remove obsolete grants';Ready=$true}
        [pscustomobject]@{Order=4;Action='Preserve data and transfer custody';Ready=$CustodyApproved}
        [pscustomobject]@{Order=5;Action='Review license removal';Ready=$CustodyApproved}
        [pscustomobject]@{Order=6;Action='Authorize asset disposition separately';Ready=$CustodyApproved}
    )
}
