# Northstar real PowerShell practice pack
This pack is entirely offline. It uses fictional objects and functions. No Microsoft Graph modules, credentials, administrator privileges, paid services or live tenant are needed.

## Start
1. Download both .ps1 files into one local folder. Inspect the source with a text editor. Use a normal, non-administrator PowerShell session.
2. Change to that folder. Dot-source the fixture script using `. ./Start-NorthstarLab.ps1`. If your organization blocks scripts, follow its policy; do not bypass it.
3. Type each exercise yourself. Use `Get-Help Where-Object -Examples` or the official docs for syntax. `Get-Member` inspects object properties.
4. Run `./Test-NorthstarLab.ps1` to verify the supplied fixture and examples. A passing test does not certify your own competency.

## Guided missions
| Mission | Goal | Verify |
|---|---|---|
| Objects | `$devices \| Get-Member` then select DeviceName,OS | Six objects |
| Filtering | Filter ComplianceState noncompliant | FIN-102 and ENG-201 |
| Sort | Filter LastCheckinDays at least 7, oldest first | HR-301 then ENG-201 |
| Booleans | Windows AND not encrypted | FIN-102 only |
| Grouping | Group by ComplianceState; inspect count and denominator | 3 compliant, 2 noncompliant, 1 unknown |
| Variables | Store failures in $failed, then project only names/departments | No source mutation |
| Pagination | Inspect page one using Get-NorthstarInventoryPage -Page 1; then use Get-NorthstarInventory | 2 vs 6 devices |
| Identity | Filter disabled users | former@northstar.example |
| CSV | Convert selected failure fields to CSV text | Header and 2 rows |
| Change planning | Get-NorthstarAccessPlan -UserPrincipalName avery@northstar.example -TargetDepartment Engineering | Approval required; original user unchanged |
| Remediation | Test-NorthstarMarker -Present $false, then $true | 1 means issue, 0 means no issue in this model |
| Custom compliance | Test-NorthstarDiscovery -EncryptionEnabled $true -CheckinDays 3 | Boolean and integer in valid JSON |

The two local functions for detection/discovery model the data contract only. In Intune, a real detection script must return the documented process exit code; custom compliance needs a matching JSON rule definition. Use authorized disposable devices and reviewed scripts for real execution. Do not run a live Graph write command based on these fixtures.

Real SDK use requires approved authentication and permissions. The browser sandbox never calls Graph; real commands such as Connect-MgGraph are not part of the offline PowerShell pack.
