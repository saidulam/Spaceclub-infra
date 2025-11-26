Param(
    [parameter(Mandatory = $true)] [String] $SQLUsername,
    [parameter(Mandatory = $true)] [String] $SQLPassword,
    [parameter(Mandatory = $true)] [String] $Environment
)
Install-Module -Name SqlServer -Scope CurrentUser -AllowClobber -Force

Import-Module SqlServer

Set-Item Env:\SuppressAzurePowerShellBreakingChangeWarnings "true"

$SQLPass = $SQLPassword | ConvertTo-SecureString -AsPlainText -Force

[pscredential]$Credential = New-Object System.Management.Automation.PSCredential ($SQLUsername, $SQLPass)

Write-Output "[INFO] Getting SQL server information from Subscription scope"
$Resourcegroups = Get-AzResourceGroup -Tag @{"environment" = "$($Environment)" }

try {
    $SQLServers = $Resourcegroups | Get-AzSqlServer 
}
catch {
    Write-Error "[ERROR] Failed to fetch SQL servers from Resource Group."
    throw
}

foreach ($Server in $SQLServers) {
    if ([string]::IsNullOrEmpty(($Server | Get-AzSqlServerVulnerabilityAssessmentSetting).StorageAccountName)) {
        Write-Output "[INFO] Server: [$($Server.ServerName)] doesn't have Vulnerability Assessment Settings, skipping Server: [$($Server.ServerName)]"
        continue
    }

    $Databases = $Server | Get-AzSqlDatabase

    foreach ($Database in $Databases) {
        ## Rule VA1282 ##
        if ($Database.databasename -eq "job-agent-db" ) {
            if ($Database | Get-AzSqlDatabaseVulnerabilityAssessmentRuleBaseline -RuleId "VA1282" -ErrorAction 'silentlycontinue') {
                Write-Output "[INFO] Database: [$($Database.databasename)] on Server: [$($Server.ServerName)] has Rule VA1282 already Applied"
            }
            else {
                try {
                    Write-Output "[INFO] Setting Rule VA1282 on Database: [$($Database.databasename)] on Server: [$($Server.ServerName)]"
                    $Database | Set-AzSqlDatabaseVulnerabilityAssessmentRuleBaseline -RuleId "VA1282" -BaselineResult @("jobs_reader")
                }
                catch {
                    Write-Error "Failed to set Rule VA1281 Baseline for Database $($Database.DatabaseName)"
                    throw
                }
            }
        }
        ## Rule VA1281 ##
        if ($Database.databasename -eq "job-agent-db") {
            if ($Database | Get-AzSqlDatabaseVulnerabilityAssessmentRuleBaseline -RuleId "VA1281" -ErrorAction 'silentlycontinue') {
                Write-Output "[INFO] Database: [$($Database.databasename)] on Server: [$($Server.ServerName)] has Rule VA1281 already Applied"
            }
            else {
                try {
                    Write-Output "[INFO] Setting Rule VA1281 on Database: [$($Database.databasename)] on Server: [$($Server.ServerName)]"
                    $Database | Set-AzSqlDatabaseVulnerabilityAssessmentRuleBaseline -RuleId "VA1281" -BaselineResult @("jobs_admin", "##MS_JobAccount##"), @("jobs_resource_manager", "##MS_JobsResourceManager##")
                }
                catch {
                    Write-Error "Failed to set Rule VA1281 Baseline for Database $($Database.DatabaseName)"
                    throw
                }
            }
        }
        ## Rule VA2108 ##
        $Query = @"
        SELECT user_name(sr.member_principal_id) AS [Principal]
        ,user_name(sr.role_principal_id) AS [Role]
        ,type_desc AS [Principal Type]
        ,authentication_type_desc AS [Authentication Type]
    FROM sys.database_role_members AS sr
    INNER JOIN sys.database_principals AS sp ON sp.principal_id = sr.member_principal_id
    WHERE sr.role_principal_id IN (
            user_id('bulkadmin'),
            user_id('db_accessadmin'),
            user_id('db_securityadmin'),
            user_id('db_ddladmin'),
            user_id('db_backupoperator'))
        OR (sr.role_principal_id = user_id('db_owner')
            AND sr.member_principal_id <> user_id('dbo'))
"@
        $Data = Invoke-Sqlcmd -ServerInstance $Server.FullyQualifiedDomainName -Database $Database.databasename -Credential $Credential -Query $Query
        if ([string]::IsNullOrEmpty($Data.Principal)) {
            Write-Output "[INFO] Database [$($Database.databasename)] on Server: [$($Server.ServerName)] does NOT require VA2108 rule applied"
        }
        else {
            Write-Output "[INFO] Setting Rule VA2108 on Database: [$($Database.databasename)] on Server: [$($Server.ServerName)]"
            $arrayList = [System.Collections.ArrayList]::new()
            $allowedPrincipals = @("db_base_deploy", "db_catalog_deploy")
            foreach ($result in $Data) {
                if ($allowedPrincipals -contains $result.Principal) {
                    $addition = $arrayList.Add(@("$($result.Principal)", "$($result.Role)", "$($result."Principal Type")", "$($result."Authentication Type")"))
                }
            }
            try {
                $Database | Set-AzSqlDatabaseVulnerabilityAssessmentRuleBaseline -RuleId "VA2108" -BaselineResult $arrayList
            }
            catch {
                Write-Error "Failed to set Rule VA2108 Baseline for Database $($Database.DatabaseName)"
                throw
            }
        }
        ## Rule VA2065 ##
        if ($Database.DatabaseName -eq "master") {
            if ($Database | Get-AzSqlDatabaseVulnerabilityAssessmentRuleBaseline -RuleId "VA2065" -ErrorAction 'silentlycontinue') {
                Write-Output "[INFO] Database: [$($Database.databasename)] on Server: [$($Server.ServerName)] has Rule VA2065 already Applied"
            }
            else {
                try {
                    Write-Output "[INFO] Setting Rule VA2065 on Database: [$($Database.databasename)] on Server: [$($Server.ServerName)]"
                    $Database | Set-AzSqlDatabaseVulnerabilityAssessmentRuleBaseline -RuleId "VA2065" -BaselineResult @("FW_Devbridge_KNS_office", "88.119.197.185", "88.119.197.185"), @("AllowAllWindowsAzureIps", "0.0.0.0", "0.0.0.0")
                }
                catch {
                    Write-Error "Failed to set Rule VA2065 Baseline for Database $($Database.DatabaseName)"
                    throw
                }
            }
        }
        ## Rule VA2109 ##
        $Query = @"
SELECT user_name(sr.member_principal_id) as [Principal]
    ,user_name(sr.role_principal_id) as [Role]
    ,type_desc as [Principal Type]
    ,authentication_type_desc as [Authentication Type]
FROM sys.database_role_members AS sr
INNER JOIN sys.database_principals AS sp ON sp.principal_id = sr.member_principal_id
WHERE sr.role_principal_id IN (
    user_id('db_datareader')
    ,user_id('db_datawriter')
    ,user_id('db_denydatareader')
    ,user_id('db_denydatawriter')
    )
"@
        $Data = Invoke-Sqlcmd -ServerInstance $Server.FullyQualifiedDomainName -Database $Database.databasename -Credential $Credential -Query $Query
        if ([string]::IsNullOrEmpty($Data.Principal)) {
            Write-Output "[INFO] Database [$($Database.databasename)] on Server: [$($Server.ServerName)] does NOT require VA2109 rule applied"
        }
        else {
            Write-Output "[INFO] Setting Rule VA2109 on Database: [$($Database.databasename)] on Server: [$($Server.ServerName)]"
            $arrayList = [System.Collections.ArrayList]::new()
            $allowedPrincipals = @("db_base_app", "db_base_deploy", "db_catalog_app", "db_catalog_deploy")
            foreach ($result in $Data) {
                if ($allowedPrincipals -contains $result.Principal) {
                    $addition = $arrayList.Add(@("$($result.Principal)", "$($result.Role)", "$($result."Principal Type")", "$($result."Authentication Type")"))
                }
            }
            try {
                $Database | Set-AzSqlDatabaseVulnerabilityAssessmentRuleBaseline -RuleId "VA2109" -BaselineResult $arrayList
            }
            catch {
                Write-Error "Failed to set Rule VA2109 Baseline for Database $($Database.DatabaseName)"
                throw
            }
        }
    }
}