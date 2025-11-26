Param(
    [parameter(Mandatory = $true)] [String] $ResourceGroupName,
    [parameter(Mandatory = $true)] [String] $SQLUsername,
    [parameter(Mandatory = $true)] [String] $SQLPassword,
    [parameter(Mandatory = $false)] [bool]$Drop
)
Install-Module -Name SqlServer -Scope CurrentUser -AllowClobber -Force

Import-Module SqlServer

Set-Item Env:\SuppressAzurePowerShellBreakingChangeWarnings "true"


$GetRolesQuery = @"
SELECT dp.name
FROM sys.database_principals dp
LEFT JOIN sys.database_role_members drm
ON dp.principal_id = drm.role_principal_id
WHERE dp.type = 'R'
AND dp.is_fixed_role != 1
AND drm.role_principal_id IS  NULL;
"@

$SQLServerRolesAzure = @("loginmanager", "dbmanager", "public", "jobs_reader")

$SQLPass = $SQLPassword | ConvertTo-SecureString -AsPlainText -Force

[pscredential]$Credential = New-Object System.Management.Automation.PSCredential ($SQLUsername, $SQLPass)

Write-Output "[INFO] Getting SQL server information from Resource Group."
try {
    $SQLServers = Get-AzSqlServer -ResourceGroupName $ResourceGroupName
}
catch {
    Write-Error "[ERROR] Failed to fetch SQL servers from Resource Group."
    throw
}

foreach ($Server in $SQLServers) {
    $Databases = $Server | Get-AzSqlDatabase

    foreach ($Database in $Databases) {
        Write-Output "[INFO] Getting Role information for Database [$($Database.DatabaseName)]."
        try {
            $Roles = Invoke-Sqlcmd -ServerInstance $Server.FullyQualifiedDomainName -Database $Database.DatabaseName -Credential $Credential -Query $GetRolesQuery
        }
        catch {
            Write-Error "[Error] Failed to run GET ROLE query on $($Server.FullyQualifiedDomainName) with User: $($Credential.Username)."
            throw
        }

        $UserCreatedRoles = $Roles | Where-Object { $SQLServerRolesAzure -notcontains $_.name }
        if ([string]::IsNullOrEmpty($UserCreatedRoles)) {
            Write-Output "[INFO] Following Database: [$($Database.DatabaseName)], doesn't have empty Roles."
        }
        else {
            Write-Output "[INFO] Following Roles on Database: [$($Database.DatabaseName)] is empty:"
            $UserCreatedRoles.name
        }
        if ($Drop -eq $true) {
            foreach ($Role in $UserCreatedRoles) {
                $DeleteEmptyRoles = @"
DROP ROLE $($Role.name);
GO
"@
                Write-Output "[INFO] Dropping Role: [$($Role.name)] on Database: [$($Database.DatabaseName)], since empty."
                try {
                    Invoke-Sqlcmd -ServerInstance $Server.FullyQualifiedDomainName -Database $Database.DatabaseName -Credential $Credential -Query $DeleteEmptyRoles
                }
                catch {
                    Write-Error "[ERROR] Failed to run DROP ROLE query on [$($Server.FullyQualifiedDomainName)] with User: $Credential.Username."
                    throw
                }
            }
        }
    }
}
Write-Output "Script finished successfully"