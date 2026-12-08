<#
.SYNOPSIS
  Inventory one Microsoft 365 tenant for consolidation planning. Writes CSVs + a summary.

.NOTES
  Needs: Microsoft.Graph (Users, Groups, Identity.DirectoryManagement), ExchangeOnlineManagement.
  Connect-MgGraph -Scopes 'User.Read.All','Group.Read.All','Organization.Read.All','Domain.Read.All' -TenantId <id>
  Connect-ExchangeOnline -Organization <tenant>.onmicrosoft.com

.EXAMPLE
  .\Get-TenantInventory.ps1 -Label TenantA -OutDir .\inventory
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Label,
    [string] $OutDir = '.\inventory',
    [switch] $SkipMailboxSizes
)
$dir = Join-Path $OutDir $Label
New-Item $dir -ItemType Directory -Force | Out-Null

# Domains
$domains = Get-MgDomain | Select-Object Id, IsVerified, IsDefault, AuthenticationType
$domains | Export-Csv (Join-Path $dir 'domains.csv') -NoTypeInformation

# Licences
$skus = Get-MgSubscribedSku | Select-Object SkuPartNumber, ConsumedUnits, @{n='Enabled';e={$_.PrepaidUnits.Enabled}}
$skus | Export-Csv (Join-Path $dir 'licences.csv') -NoTypeInformation

# Users
$props = 'Id','DisplayName','UserPrincipalName','Mail','AccountEnabled','UserType','AssignedLicenses','SignInActivity','CreatedDateTime'
$users = Get-MgUser -All -Property $props -ErrorAction SilentlyContinue
if (-not $users) { $users = Get-MgUser -All -Property ($props | Where-Object { $_ -ne 'SignInActivity' }) }   # SignInActivity needs P1 + AuditLog.Read.All
$users | Select-Object DisplayName, UserPrincipalName, Mail, AccountEnabled, UserType, CreatedDateTime,
    @{n='Licensed';e={ [bool]$_.AssignedLicenses.Count }},
    @{n='LastSignIn';e={ $_.SignInActivity.LastSignInDateTime }} |
    Export-Csv (Join-Path $dir 'users.csv') -NoTypeInformation

# Groups and Teams
$groups = Get-MgGroup -All -Property Id,DisplayName,Mail,GroupTypes,SecurityEnabled,MailEnabled,ResourceProvisioningOptions
$groups | Select-Object DisplayName, Mail, SecurityEnabled, MailEnabled,
    @{n='Type';e={ if ($_.GroupTypes -contains 'Unified') { 'M365' } elseif ($_.MailEnabled) { 'Distribution/MailSec' } else { 'Security' } }},
    @{n='Team';e={ $_.ResourceProvisioningOptions -contains 'Team' }} |
    Export-Csv (Join-Path $dir 'groups.csv') -NoTypeInformation

# Mailboxes
$mbx = Get-EXOMailbox -ResultSize Unlimited -Properties ArchiveStatus |
    Select-Object DisplayName, PrimarySmtpAddress, RecipientTypeDetails, ArchiveStatus
if (-not $SkipMailboxSizes) {
    foreach ($m in $mbx) {
        $s = Get-EXOMailboxStatistics -Identity $m.PrimarySmtpAddress -ErrorAction SilentlyContinue
        $gb = if ($s) { [math]::Round(($s.TotalItemSize.ToString() -replace '.*\(([\d,]+) bytes\).*','$1' -replace ',','') / 1GB, 2) } else { $null }
        $m | Add-Member -NotePropertyName SizeGB -NotePropertyValue $gb
    }
}
$mbx | Export-Csv (Join-Path $dir 'mailboxes.csv') -NoTypeInformation

$summary = [pscustomobject]@{
    Tenant          = $Label
    Domains         = ($domains | Where-Object IsVerified).Count
    UsersEnabled    = ($users | Where-Object AccountEnabled).Count
    UsersLicensed   = ($users | Where-Object { $_.AssignedLicenses.Count }).Count
    Guests          = ($users | Where-Object UserType -eq 'Guest').Count
    Groups          = $groups.Count
    Teams           = ($groups | Where-Object { $_.ResourceProvisioningOptions -contains 'Team' }).Count
    UserMailboxes   = ($mbx | Where-Object RecipientTypeDetails -eq 'UserMailbox').Count
    SharedMailboxes = ($mbx | Where-Object RecipientTypeDetails -eq 'SharedMailbox').Count
    MailboxGB       = if ($SkipMailboxSizes) { 'skipped' } else { [math]::Round(($mbx | Measure-Object SizeGB -Sum).Sum, 1) }
}
$summary | Export-Csv (Join-Path $dir 'summary.csv') -NoTypeInformation
$summary | Format-List
