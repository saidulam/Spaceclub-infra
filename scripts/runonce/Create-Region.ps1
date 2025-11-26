[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)] $key,
    [Parameter(Mandatory = $true)] $name,
    [Parameter(Mandatory = $true)] $serverName,
    [Parameter(Mandatory = $true)] $serverRG,
    [Parameter(Mandatory = $false)] $replicaName = 'NULL',
    [Parameter(Mandatory = $false)] $replicaRG = 'NULL'
)

$query = @"
--BEGIN TRAN

DECLARE @key nvarchar(100)
DECLARE @name nvarchar(100)
DECLARE @serverName nvarchar(100)
DECLARE @serverRG nvarchar(100)
DECLARE @replicaName nvarchar(100)
DECLARE @replicaRG nvarchar(100)

SET @key = '$key'
SET @name = '$name'
SET @serverName = '$serverName'
SET @serverRG = '$serverRG'
SET @replicaName = '$replicaName'
SET @replicaRG = '$replicaRG'

IF NOT EXISTS (SELECT 1 FROM administration.regions WHERE [Key] = @key)
INSERT INTO administration.regions (
	[Id],
	[Name],
	[Key],
	[ServerName],
	[ServerResourceGroup],
	[ServerReplicaName],
	[ServerReplicaResourceGroup],
	[CreatedOn],
	[UpdatedOn],
	[CreatedBy],
	[UpdatedBy]
) VALUES (
	NEWID(),
    @name,
    @key,
    @serverName,
    @serverRG,
    @replicaName,
    @replicaRG,
    GETUTCDATE(),
    GETUTCDATE(),
    'Manual',
    'Manual'
)

SELECT * FROM administration.regions
-- DELETE FROM administration.regions WHERE [Key] = '$key'
--ROLLBACK
"@

$query | Out-Host