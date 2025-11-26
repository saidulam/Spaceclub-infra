param(
    [Parameter(Mandatory = $true)] $ResourceGroupName,
    [Parameter(Mandatory = $true)] $SqlServerName,
    [Parameter(Mandatory = $true)] $LogAnalyticsName,
    [Parameter(Mandatory = $true)] $AnalyticsResourceGroupName,
    [Parameter()]$AuditActionGroup = @("SUCCESSFUL_DATABASE_AUTHENTICATION_GROUP", "FAILED_DATABASE_AUTHENTICATION_GROUP")
)

$WorkspaceId = (Get-AzOperationalInsightsWorkspace -name $LogAnalyticsName -resourcegroup $AnalyticsResourceGroupName).ResourceId

Set-AzSqlServerAudit -ResourceGroupName $ResourceGroupName -ServerName $SqlServerName -LogAnalyticsTargetState Enabled -AuditActionGroup $AuditActionGroup -WorkspaceResourceId $WorkspaceId