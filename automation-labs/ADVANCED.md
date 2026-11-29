# Advanced native PowerShell engineering: from reporting to approved change
Use these files in an ordinary non-admin PowerShell environment if script execution is allowed. Inspect the files first. Do not bypass a policy or use real credentials. Everything operates on copies of fictional objects. No Graph SDK, network, registry or file-writing commands are present.

## 1. Learn the building blocks
- Function: named reusable procedure. Parameters are its inputs. ValidateSet and ValidateRange reject unsupported values before the function runs.
- Array: ordered collection. A hashtable stores key/value state. PSCustomObject gives named properties to pipeline records.
- while/do: repeat until a condition changes. A retry budget bounds work. try/catch handles terminating errors; a thrown error stops unsafe processing.
- Desired state: approved target condition. Delta: difference from current state. Idempotence: running again after convergence proposes no additional change.
- ShouldProcess: standard advanced-function contract for -WhatIf and -Confirm. It is not approval or a replacement for checking authorization.
- Audit record: selected fields describing actor/target, result and approval. A successful write still needs verification.

## 2. Start
Download Advanced-NorthstarLab.ps1 and Test-AdvancedNorthstarLab.ps1 into the same folder. Open PowerShell there. If your policy permits, dot-source the fixture: `. ./Advanced-NorthstarLab.ps1`. Run individual commands rather than simply reading answers. If blocked, follow your organization's approved process; do not change the policy.

## 3. Guided exercises
1. Inspect `New-LabDirectory | Get-Member`. Identify department, approval, enabled status and group collection. Explain why group membership is not a license.
2. Run `$r = Read-LabDirectory`. Inspect `$r.Trace | Format-Table` and `$r.Records`. Predict the 429 and explain virtual versus real Retry-After.
3. Run `Read-LabDirectory -MaxAttempts 1`. Observe a terminating error. Write a try/catch that records a safe message and does not proceed.
4. Run `$plan = @(New-LabMembershipPlan -Records $r.Records)`. Explain why U-101, U-103, U-104 and U-105 do not appear. Confirm U-102 only.
5. Run `$dry = Invoke-LabMembershipPlan -Records $r.Records -Plan $plan -ApprovalId CHG-LAB-901 -WhatIf`. Inspect audit and unchanged group. Explain why dry run must not mutate state.
6. Run without ApprovalId. Inspect AwaitingApproval. Then, for the fictional approved change only, run `$out = Invoke-LabMembershipPlan -Records $r.Records -Plan $plan -ApprovalId CHG-LAB-901` and approve the fictional confirmation if prompted. Inspect result and original input.
7. Replan against `$out.Records`. Expect zero changes. Reapply original plan against copied output; expect AlreadyPresent.
8. Construct an out-of-scope plan for U-103 and observe Rejected. Explain why least privilege also needs business scope and approval.
9. Run `Get-LabOffboardPlan -UserId U-102 -Records $out.Records`; repeat with `-CustodyApproved $true`. Compare license and disposition readiness. This is planning only.
10. Export selected audit fields as CSV **text** via ConvertTo-Csv; do not export personal information.
11. Open the fixture source and modify a copy of the plan function to return an explicit reason for skipped records. Add a negative-control test; never use this fixture against Graph.
12. Run `./Test-AdvancedNorthstarLab.ps1` only if permitted. These are supplied fixture assertions, not a personal competency score.

## 4. Bridge to real Graph
Delegated authentication uses a signed-in identity and consented scopes; app-only uses an application identity and applicable application permissions/consent. Inspect context and role before any operation. Certificate or supported managed identity can be used for app-only SDK authentication; do not hard-code credentials. Use documented permissions for each API, actual continuation URLs, and Retry-After. Do not replace the fixture with live write commands without an authorized test tenant, approved change and a real rollback/evidence plan.

References: https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands ; https://learn.microsoft.com/en-us/graph/throttling ; https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_functions_cmdletbindingattribute ; https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_try_catch_finally .
