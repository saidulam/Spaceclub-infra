param(
[Parameter(Mandatory=$true)] $AdminUserPassword,
[Parameter(Mandatory=$true)] $AdminUserPasswordNew
)

$AdminUserNames =@('admin.one@yscqtest01.onmicrosoft.com',`
'admin.two@yscqtest02.onmicrosoft.com',`
'admin.three@yscqtest03.onmicrosoft.com',`
'admin.four@yscqtest04.onmicrosoft.com',`
'admin.five@yscqtest05.onmicrosoft.com',`
'admin.company@ysccompany.onmicrosoft.com')

function Change-Password ([string]$userName, [string]$userPassword, [string]$userPasswordNew){
    [securestring]$secStringPassword = ConvertTo-SecureString $userPassword -AsPlainText -Force
	[securestring]$secStringPasswordNew = ConvertTo-SecureString $userPasswordNew -AsPlainText -Force
    [pscredential]$credObject = New-Object System.Management.Automation.PSCredential ($userName, $secStringPassword)
    Connect-AzureAD -Credential $credObject
    $AdUsers = Get-AzureADUser |Where-Object {$_.UserPrincipalName -notlike "*#EXT#*"}
    foreach ($AdUser in $AdUsers){
        "Setting new password to user: "+$AdUser.UserPrincipalName | Out-Host
        Set-AzureADUserPassword -ObjectId $AdUser.ObjectId -Password $secStringPasswordNew
        #$AdUser.ObjectId | Out-Host

    }
}

foreach ($AdminUserName in $AdminUserNames) {Change-Password $AdminUserName $AdminUserPassword $AdminUserPasswordNew}