Param(
    [string] $DatabaseServerName,
    [int] $PrecentageToAlert,
    [string] $environmentName,
    [string] $SendgridToken,
    [string[]] $emails
)
$json = @"
{
    "Basic": {
        "50" : "100",
        "100" : "200",
        "200" : "500"
    },
    "Standard": {
        "50" : "100",
        "100" : "200",
        "200" : "500"
    },
    "Premium": {
        "125" : "50",
        "250" : "100"
    }
}
"@
$SQLElasticSku = $json | ConvertFrom-Json
function Get-IfMoreThanOne($item, $resource) {
    if ($item.count -gt 1) {
        Write-Error "Found more than 1 item of : $resource"
        throw
    }
}
function Send-Alert ($environmentName, $PoolName, $Usage, $token, $email, $DatabaseServerName) {
    $Body = @{
        "personalizations" = @(
            @{
                "to"      = @(
                    @{
                        "email" = "$email"
                    }
                )
                "subject" = "YSCQ $(($environmentName).ToUpper()) Elastic Pool Alert"
            }
        )
        "content"          = @(
            @{
                "type"  = "text/plain"
                "value" = "The following SQL Elastic Pool is reaching its database quantity limitation: `n$DatabaseServerName\$PoolName `nAt the given moment, its used at: $Usage"
            }
        )
        "from"             = @{
            "email" = "YSCQ$($environmentName)alert@ysc.com"
            "name"  = "YSCQ $(($environmentName).ToUpper()) Alert"
        }
    }
    
    $BodyJson = $Body | ConvertTo-Json -Depth 4
    $token = "$SendgridToken"
    $Header = @{
        "authorization" = "Bearer $token"
    }
    #send the mail through Sendgrid
    $Parameters = @{
        Method      = "POST"
        Uri         = "https://api.sendgrid.com/v3/mail/send"
        Headers     = $Header
        ContentType = "application/json"
        Body        = $BodyJson
    }
    Invoke-RestMethod @Parameters
}

try {
    Write-Host "Getting SQL Server $DatabaseServerName"
    $HostName = $DatabaseServerName.SubString(0, $DatabaseServerName.Length - ".database.windows.net".Length)
    $SQLServer = Get-AzSqlServer -ServerName $HostName
    if (!$SQLServer) {
        $SQLServer = Get-AzSqlServer | Get-AzSqlDatabaseFailoverGroup | Where-Object -FilterScript { $_.FailoverGroupName -eq $HostName -and $_.ReplicationRole -eq 'Primary' } | Get-AzSqlServer
    }
    Get-IfMoreThanOne -item $SQLServer -resource "SQL Server"
    Write-Host "Found SQL Server : $($SQLServer.ServerName)"
}
catch {
    Write-Error "Failed to find SQL Server, please review if it exist"
    throw
}

try {
    Write-Host "Getting SQL Elastic Pool on SQL Server: $($SQLServer.ServerName)"
    $SQLElasticPool = Get-AzSqlElasticPool -ServerName $SQLServer.ServerName -ResourceGroupName $SQLServer.ResourceGroupName
    Get-IfMoreThanOne -item $SQLElasticPool -resource "SQL Elastic Pool"
    Write-Host "Found SQL Elastic Pool : $($SQLElasticPool.ElasticPoolName)"
}
catch {
    Write-Error "Failed to find SQL Elastic Pool, please review if it exist : $($SQLServer.ServerName)"
    throw
}

if ($SQLElasticSku.$($SQLElasticPool.Edition).$($SQLElasticPool.Dtu)) {
    $DatabaseLimit = $SQLElasticSku.$($SQLElasticPool.Edition).$($SQLElasticPool.Dtu)
}
else {
    if ($SQLElasticSku.$($SQLElasticPool.Edition) -eq "Basic" -or "Standard") {
        $DatabaseLimit = "500"
    }
    else {
        $DatabaseLimit = "100"
    }
}

Write-Host "Checking if Database limit was reached"
$databaseCount = (Get-AzSqlElasticPoolDatabase -ElasticPoolName $SQLElasticPool.ElasticPoolName -ServerName $SQLServer.ServerName -ResourceGroupName $SQLServer.ResourceGroupName).Count
$UsedSpace = $databaseCount / $DatabaseLimit
$UsedPrecentage = $UsedSpace.ToString("P")
$Usage = "${UsedPrecentage} (${databaseCount} / ${DatabaseLimit})"
if ($UsedSpace -gt ($PrecentageToAlert / 100)) {
    foreach ($email in $emails) {
        Write-Host "Limit was reached, currently used: $Usage Database Usage. `nEmail will be sent"
        Send-Alert -environmentName $environmentName -PoolName $SQLElasticPool.ElasticPoolName -Usage $Usage -token $SendgridToken -email $email -DatabaseServerName $DatabaseServerName
    }
}
else {
    Write-Host "Database limit was not reached, currently used: $Usage Database Usage."
}
