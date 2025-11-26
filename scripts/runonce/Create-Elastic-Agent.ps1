[CmdletBinding()]
Param(
    [Parameter(Mandatory = $true, HelpMessage = "Database name")]
    [Alias("dn")]
    [string]
    [ValidateNotNullOrEmpty()]
    $dbName,

    [Parameter(Mandatory = $true, HelpMessage = "Agent name")]
    [Alias("an")]
    [string]
    [ValidateNotNullOrEmpty()]
    $agentName,

    [Parameter(Mandatory = $true, HelpMessage = "Resource group name")]
    [Alias("rgn")]
    [string]
    [ValidateNotNullOrEmpty()]
    $resourceGroupName,

    [Parameter(Mandatory = $true, HelpMessage = "Server name")]
    [Alias("sn")]
    [string]
    [ValidateNotNullOrEmpty()]
    $serverName,

    [Parameter(Mandatory = $true, HelpMessage = "Master username to create")]
    [Alias("musr")]
    [string]
    [ValidateNotNullOrEmpty()]
    $masterUsername,

    [Parameter(Mandatory = $true, HelpMessage = "Master user to create pwd")]
    [Alias("mpswd")]
    [string]
    [ValidateNotNullOrEmpty()]
    $masterUserPswd,

    [Parameter(Mandatory = $true, HelpMessage = "Job user username")]
    [Alias("jusr")]
    [string]
    [ValidateNotNullOrEmpty()]
    $jobuserUsername,

    [Parameter(Mandatory = $true, HelpMessage = "Job user password")]
    [Alias("jpswd")]
    [string]
    [ValidateNotNullOrEmpty()]
    $jobuserPswd
)
Write-Host "Creating azure elastic job agent using database $dbName on server $serverName"

try {
    $agent = $null
    try {
        $agent = Get-AzSqlElasticJobAgent -ResourceGroupName $resourceGroupName -ServerName $serverName -Name $agentName
    }
    catch {
        Write-Host "Agent not found, creating new one"
    }
    
    if ($null -eq $agent) {
        $agent = New-AzSqlElasticJobAgent -ResourceGroupName $resourceGroupName -ServerName $serverName -DatabaseName $dbName -Name $agentName
        Write-Host "Agent created"
    }

    Write-Host "Setting up agent users"
    $loginPasswordSecureMaster = (ConvertTo-SecureString -String $masterUserPswd -AsPlainText -Force)
    $loginPasswordSecureJob = (ConvertTo-SecureString -String $jobuserPswd -AsPlainText -Force)
    $jobCred = $null
    $masterCred = $null
    try {
        $jobCred = $agent | Get-AzSqlElasticJobCredential -Name $jobuserUsername
    }
    catch {
        Write-Host "Job credentials do not exist, creating them"
    }
    
    if ($null -eq $jobCred) {
        $jobCred = New-Object -TypeName "System.Management.Automation.PSCredential" -ArgumentList $jobuserUsername, $loginPasswordSecureJob
        $jobCred = $agent | New-AzSqlElasticJobCredential -Name $jobuserUsername -Credential $jobCred
    }

    try {
        $masterCred = $agent | Get-AzSqlElasticJobCredential -Name $masterUsername
    }
    catch {
        Write-Host "Master credentials do not exist, creating them"
    }
    
    if ($null -eq $masterCred) {
        $masterCred = New-Object -TypeName "System.Management.Automation.PSCredential" -ArgumentList $masterUsername, $loginPasswordSecureMaster
        $masterCred = $agent | New-AzSqlElasticJobCredential -Name $masterUsername -Credential $masterCred
    }
    Write-Host "Agent credentials set up"
}
catch {
    Write-Error -Message:"An error has occurred $($Global:Error[0])" -Category:NotSpecified -ErrorAction:Stop
    $PSCmdlet.WriteError($Global:Error[0])
    throw
}
