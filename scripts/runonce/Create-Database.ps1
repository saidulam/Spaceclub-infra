[CmdletBinding()]
Param(
    [Parameter(Mandatory = $true, HelpMessage = "Database name")]
    [Alias("dn")]
    [string]
    [ValidateNotNullOrEmpty()]
    $dbName,

    [Parameter(Mandatory = $false, HelpMessage = "Setup for elastic jobs")]
    [Alias("el")]
    [bool]
    [ValidateNotNullOrEmpty()]
    $setupForElasticJobs = $true,

    [Parameter(Mandatory = $true, HelpMessage = "Resource group name")]
    [Alias("rgn")]
    [string]
    [ValidateNotNullOrEmpty()]
    $resourceGroupName,

    [Parameter(Mandatory = $false, HelpMessage = "Server name")]
    [Alias("sn")]
    [string]
    [ValidateNotNullOrEmpty()]
    $serverName,

    [Parameter(Mandatory = $false, HelpMessage = "User name to be used to execute jobs")]
    [Alias("usr")]
    [string]
    [ValidateNotNullOrEmpty()]
    $dbUserName,

    [Parameter(Mandatory = $false, HelpMessage = "Sql admin user to run user creation queries")]
    [Alias("ausr")]
    [string]
    [ValidateNotNullOrEmpty()]
    $dbAdminUsername,

    [Parameter(Mandatory = $false, HelpMessage = "Sql admin user password")]
    [Alias("apswd")]
    [string]
    [ValidateNotNullOrEmpty()]
    $dbAdminPswd,

    [Parameter(Mandatory = $false, HelpMessage = "Elastic pool name")]
    [Alias("ep")]
    [string]
    [ValidateNotNullOrEmpty()]
    $elasticPoolName
)

Write-Host 'Getting azure sql server '$serverName
$server = Get-AzSqlServer -ResourceGroupName $resourceGroupName -ServerName $serverName

try {
    Write-Host 'Creating new database with the name '$dbName
    $db = $null
    $exists = $false
    try {
        $db = $server | Get-AzSqlDatabase -DatabaseName $dbName
        $exists = $true
    }
    catch {
        Write-Host "Database" $dbName " not found, creating new one"
    }
    
    if ($null -eq $db) {
        $db = $server | New-AzSqlDatabase -DatabaseName $dbName -ElasticPoolName $elasticPoolName
    }
}
catch {
    Write-Error $_.Exception.Message
    Write-Error -Message:"Could not create database" -Category:NotSpecified -ErrorAction:Stop
    $PSCmdlet.WriteError($Global:Error[0])
}

try {
    if ($true -eq $setupForElasticJobs -and $false -eq $exists) {
        if ([string]::IsNullOrEmpty($dbAdminUsername) -or [string]::IsNullOrEmpty($dbAdminPswd) -or [string]::IsNullOrEmpty($dbUserName)) {
            Write-Error -Message:"Setup for elastic jobs was initiated but one of the sql user data parameters were missing" -Category:NotSpecified -ErrorAction:Stop
        }
        $grantRightsQuery = "CREATE USER $dbUsername FROM LOGIN  $dbUsername; GRANT ALTER, INSERT, SELECT, DELETE, UPDATE, REFERENCES on SCHEMA::dbo TO $dbUsername; GRANT CREATE TABLE TO $dbUsername; "
        Write-Host 'Creating elastic job user'
        
        $params = @{
            'Database'        = $db.DatabaseName
            'ServerInstance'  = $server.FullyQualifiedDomainName
            'Username'        = $dbAdminUsername
            'Password'        = $dbAdminPswd
            'OutputSqlErrors' = $true
            'Query'           = $grantRightsQuery
        }
        Write-Host @params
        Invoke-Sqlcmd @params
    }
    Write-Host "Database created"
}
catch {
    Write-Error $_.Exception.Message
    Write-Error -Message:"Could not create database" -Category:NotSpecified -ErrorAction:Stop
    $PSCmdlet.WriteError($Global:Error[0])
    throw
}
