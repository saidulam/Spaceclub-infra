[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)] $serverName,
    [Parameter(Mandatory = $true)] $databaseName,
    [Parameter(Mandatory = $true)] $adminName,
    [Parameter(Mandatory = $true)] $adminPassword,
    [Parameter(Mandatory = $true)] $appUserName,
    [Parameter(Mandatory = $true)] $appPassword,
    [Parameter(Mandatory = $true)] $deployUserName,
    [Parameter(Mandatory = $true)] $deployPassword,
    [parameter(Mandatory = $false)] [bool]$needtochangepassword
)
function get-ifSQLserverUserexsist($result, $sqlUserName) {
    if ($result -contains $sqlUserName) {
        return $true
    }
    return $false
}
function set-SQLUser($Username, $password) {
    $query = @"
CREATE USER [$Username] WITH PASSWORD = '$password';
ALTER ROLE [db_datareader] ADD MEMBER [$Username];
ALTER ROLE [db_datawriter] ADD MEMBER [$Username];
GRANT EXEC TO [$username];
"@
    if ($username -like "*deploy*") {
        $query += @"
ALTER ROLE [db_ddladmin] ADD MEMBER [$Username]
"@
    }
    try {
        $result = Invoke-SQLCmd -Serverinstance $serverName -Database $databaseName -ConnectionTimeout 300 -QueryTimeout 600 -Username $adminName -Password $adminPassword -Query $query
        $result | Out-Host
    }
    catch {
        Write-Error $_.Exception.Message
        Exit 1
    }
}
function new-SQLUserorchangepassword($usrcheck, $username, $password) {
    if ($usrcheck -eq $false) {
        Write-Host "Creating User: $($username) in DB"
        set-SQLUser -Username $username -password $password
    }
    elseif ($usrcheck -eq $true -and $needtochangepassword -eq $true) {
        $query = @"
ALTER USER [$username] WITH PASSWORD = '$password';
"@
        Write-Host "Changing User: $username password"
        Invoke-SQLCmd -Serverinstance $serverName -Database $databaseName -ConnectionTimeout 300 -QueryTimeout 600 -Username $adminName -Password $adminPassword -Query $query
    }
    else {
        Write-Host "Nothing was done for User: $Username"
    }
}

Write-Host "Getting user List"
$query = @"
SELECT name AS username
FROM sys.database_principals
WHERE type NOT IN ('A', 'G', 'R', 'X') AND sid IS NOT NULL AND name != 'guest' AND authentication_type = 2
ORDER BY username;
"@
try {
    $result = Invoke-SQLCmd -Serverinstance $serverName -Database $databaseName -ConnectionTimeout 300 -QueryTimeout 600 -Username $adminName -Password $adminPassword -Query $query
}
catch {
    Write-Error $_.Exception.Message
    Exit 1
}
Write-Host "The following users were found in database: $($result.username)"
$containsappUsr = get-ifSQLserverUserexsist -result $result.username -sqlUserName $appUserName
new-SQLUserorchangepassword -usrcheck $containsappUsr -username $appUserName -password $appPassword
$containsdeployUsr = get-ifSQLserverUserexsist -result $result.username -sqlUserName $deployUserName
new-SQLUserorchangepassword -usrcheck $containsdeployUsr -username $deployUserName -password $deployPassword
