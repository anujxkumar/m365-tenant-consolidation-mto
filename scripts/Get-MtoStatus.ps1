<#
.SYNOPSIS
  Show multitenant organization (MTO) membership and cross-tenant access partners for the connected tenant.
.NOTES
  Connect-MgGraph -Scopes 'MultiTenantOrganization.Read.All','Policy.Read.All'
#>
$mto = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/tenantRelationships/multiTenantOrganization'
"MTO: $($mto.displayName)  state: $($mto.state)"

$tenants = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/tenantRelationships/multiTenantOrganization/tenants'
$tenants.value | ForEach-Object {
    [pscustomobject]@{ Tenant = $_.displayName; TenantId = $_.tenantId; Role = $_.role; State = $_.state.ToString() }
} | Format-Table -AutoSize

$partners = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/policies/crossTenantAccessPolicy/partners'
$partners.value | ForEach-Object {
    [pscustomobject]@{
        TenantId           = $_.tenantId
        InboundAutoRedeem  = $_.automaticUserConsentSettings.inboundAllowed
        OutboundAutoRedeem = $_.automaticUserConsentSettings.outboundAllowed
        IsInMto            = $_.isInMultiTenantOrganization
    }
} | Format-Table -AutoSize
