[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)] $srcServerName,
    [Parameter(Mandatory = $true)] $dstServerName,
    [Parameter(Mandatory = $true)] $adminName,
    [Parameter(Mandatory = $true)] $adminPassword,
    [Parameter(Mandatory = $true)] $baseAppUserName,
    [Parameter(Mandatory = $true)] $baseAppPassword,
    [Parameter(Mandatory = $true)] $baseDeployUserName,
    [Parameter(Mandatory = $true)] $baseDeployPassword,
    [Parameter(Mandatory = $true)] $catalogAppUserName,
    [Parameter(Mandatory = $true)] $catalogAppPassword,
    [Parameter(Mandatory = $true)] $catalogDeployUserName,
    [Parameter(Mandatory = $true)] $catalogDeployPassword
)

Write-Host "Getting all databases"
$query = @"
SELECT d.name AS DatabaseName
FROM sys.databases d
    INNER JOIN sys.database_service_objectives dso ON dso.database_id = d.database_id
WHERE dso.edition <> 'System'
ORDER BY 1;
"@
try {
    $databases = Invoke-SQLCmd -Serverinstance $srcServerName -Database "master" -QueryTimeout 600 -Username $adminName -Password $adminPassword -Query $query
}
catch {
    Write-Error $_.Exception.Message
    Exit 1
}

$srcServerShortName = $srcServerName.Replace(".database.windows.net", "")

$current = 1
foreach ($database in $databases) {
    Write-Host "Initiating database copy (${current}/$($databases.Length)): $($database.DatabaseName)"
    $query = @"
CREATE DATABASE [$($database.DatabaseName)]
    AS COPY OF [$srcServerShortName].[$($database.DatabaseName)];
"@
    Invoke-SQLCmd -Serverinstance $dstServerName -Database "master" -QueryTimeout 600 -Username $adminName -Password $adminPassword -Query $query
    $current = $current + 1
}

Write-Host "Waiting for all copy operations to complete..."
# https://learn.microsoft.com/en-us/archive/blogs/cbiyikoglu/database-copy-command-handling-asynchronous-execution-in-t-sql
$query = @"
DECLARE @error_code int,
        @error_severity int,
        @error_state int;
WHILE EXISTS(SELECT 1 FROM sys.databases WHERE state_desc NOT IN ('ONLINE'))
BEGIN
    IF EXISTS(SELECT 1 FROM sys.databases WHERE state_desc NOT IN ('ONLINE','COPYING'))
    BEGIN
        SELECT TOP 1 @error_code = error_code, @error_severity = error_severity, @error_state = error_state FROM sys.dm_database_copies WHERE error_code IS NOT NULL;
        RAISERROR (@error_code, @error_severity, @error_state);
        BREAK
    END
    ELSE
        -- Delay for another 30 seconds
        WAITFOR DELAY '00:00:30.000'
END
"@
Invoke-SQLCmd -Serverinstance $dstServerName -Database "master" -QueryTimeout 1800 -Username $adminName -Password $adminPassword -Query $query

foreach ($database in $databases) {
    Write-Host "Processing database copy: $($database.DatabaseName)"
    $appUserName = If ($database.DatabaseName -eq "catalog") {$catalogAppUserName} Else {$baseAppUserName}
    $appPassword = If ($database.DatabaseName -eq "catalog") {$catalogAppPassword} Else {$baseAppPassword}
    $deployUserName = If ($database.DatabaseName -eq "catalog") {$catalogDeployUserName} Else {$baseDeployUserName}
    $deployPassword = If ($database.DatabaseName -eq "catalog") {$catalogDeployPassword} Else {$baseDeployPassword}
    & "$PSScriptRoot/Create-DbUsers.ps1" -serverName $dstServerName -databaseName $database.DatabaseName -adminName $adminName -adminPassword $adminPassword -appUserName $appUserName -appPassword $appPassword -deployUserName $deployUserName -deployPassword $deployPassword -needtochangepassword $true
}
