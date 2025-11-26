Param(
    [string] $secretDatabaseCatalog = "ConnectionStrings--Database",
    [string] $secretMessagingDatabase = "ConnectionStrings--MessagingDatabase",
    [string] $secretServiceBusNamespace = "ServiceBus--Namespace",
    [string] $secretTenantDatabaseUKS = "ConnectionStrings--TenantDatabase-UkSouth",
    [string] $secretTenantDatabaseEUW = "ConnectionStrings--TenantDatabase-EuWest",
    [string] $secretTenantDatabaseUSE = "ConnectionStrings--TenantDatabase-UsEast",
    [string] $secretTenantDatabaseAUE = "ConnectionStrings--TenantDatabase-AuEast",
    [string] $secretRedis = "ConnectionStrings--Redis",
    [string] $secretSmtpPassword = "Smtp--Password",
    [string] $secretSmtpUsername = "Smtp--Username",
    [string] $secretGoogleClientID = "ExternalAuth--Google--ClientId",
    [string] $secretGoogleClientSecret = "ExternalAuth--Google--ClientSecret",
    [string] $secretLinkedInClientID = "ExternalAuth--LinkedIn--ClientId",
    [string] $secretLinkedInclientSecret = "ExternalAuth--LinkedIn--ClientSecret",
    [string] $secretMicrosoftClientID = "ExternalAuth--Microsoft--ClientId",
    [string] $secretMicrosfotClientSecret = "ExternalAuth--Microsoft--ClientSecret",
    [string] $secretB2cClientID = "ExternalAuth--b2c--ClientId",
    [string] $secretB2cClientSecret = "ExternalAuth--b2c--ClientSecret",
    [string] $secretB2cTenant = "ExternalAuth--b2c--TenantId",
    [string] $secretDuendeLicenseKey = "Duende--LicenseKey",
    [string] $secretDatabasePassword = "Database--Password",
    [string] $secretDatabaseUsername = "Database--Username",
    [string] $secretSnowflakePassword = "Snowflake--Password",
    [string] $secretSnowflakeUsername = "Snowflake--Username",
    [string] $secretUserAssignedIdentityClientID = "UserAssignedIdentity--ClientId",
    [string] $secretTermsAndConditionsSigningPassword = "AnonymousTermsAndConditionsSigning--Password",
    [string] $secretLearningJourneyApiPassword = "LearningJourney--Api--Password",
    [string] $secretLearningJourneyExternalStrataApiKey = "LearningJourney--ExternalStrataApi--ApiKey",
    [string] $catalogsqlServerHostname,
    [string] $catalogdatabaseName,
    [string] $catalogsqlUsername,
    [string] $catalogsqlPwd,
    [string] $messagingsqlServerHostname,
    [string] $messagingdatabaseName,
    [string] $messagingsqlUsername,
    [string] $messagingsqlPwd,
    [string] $tenantsqlServerHostnameUKS,
    [string] $tenantdatabaseNameUKS,
    [string] $tenantsqlUsernameUKS,
    [string] $tenantsqlPwdUKS,
    [string] $tenantsqlServerHostnameEUW,
    [string] $tenantdatabaseNameEUW,
    [string] $tenantsqlUsernameEUW,
    [string] $tenantsqlPwdEUW,
    [string] $tenantsqlServerHostnameUSE,
    [string] $tenantdatabaseNameUSE,
    [string] $tenantsqlUsernameUSE,
    [string] $tenantsqlPwdUSE,
    [string] $tenantsqlServerHostnameAUE,
    [string] $tenantdatabaseNameAUE,
    [string] $tenantsqlUsernameAUE,
    [string] $tenantsqlPwdAUE,
    [string] $resourceGroupName,
    [string] $SmtpPassword,
    [string] $SmtpUsername,
    [string] $DatabasePassword,
    [string] $DatabaseUsername,
    [string] $SnowflakePassword,
    [string] $SnowflakeUsername,
    [string] $CertificateName,
    [string] $addCertificate = "false",
    [string] $skipRegions = "false",
    [string] $skipRegionEUW = "false",
    [string] $skipRegionUSE = "false",
    [string] $skipRegionAUE = "false",
    [string] $googleClientId,
    [string] $googleClientSecret,
    [string] $linkedInClientId,
    [string] $linkedInClientSecret,
    [string] $microsoftClientId,
    [string] $microsoftClientSecret,
    [string] $b2cClientId,
    [string] $b2cClientSecret,
    [string] $b2cTenant,
    [string] $secretRedisSecret,
    [string] $userAssignedIdentity,
    [string] $addDuendeLicenseKey = "false",
    [string] $DuendeLicenseKey = "notApplicable",
    [string] $termsAndConditionsSigningPassword,
    [string] $learningJourneyApiPassword,
    [string] $learningJourneyExternalStrataApiKey
)
function get-databaseconnectionstring($sqlServerHostname, $databaseName, $sqlUsername, $sqlPwd) {
    function find-ifempty($string) {
        if ([string]::IsNullOrEmpty($string)) {
            Write-Host "a string parameter was empty, review string bellow to verify `n Data Source=$($sqlServerHostname);Database=$($databaseName);User Id=$($sqlUsername);password=$($sqlPwd)"
            throw 
        }
    }
    try {
        find-ifempty $sqlServerHostname
        find-ifempty $databaseName
        find-ifempty $sqlUsername
        find-ifempty $sqlPwd
        $string = "Data Source=$($sqlServerHostname);Database=$($databaseName);User Id=$($sqlUsername);password=$($sqlPwd)"
        return $string
    }
    catch {
        throw
    }
}
function get-servicebusfullyqualifiednamespace($resourceGroupName) {
    try {
        $servicebus = Get-AzServiceBusNamespace | Where-Object { $_.ResourceGroupName -like $resourceGroupName }
        if ($servicebus.Length -gt 1) {
            Write-Host "Found more than 1 service bus in resourcegroup"
            throw
        }
        else {
            $uri = New-Object System.Uri($servicebus.ServiceBusEndpoint)
            return $uri.Host
        }
    }
    catch {
        Write-Error "Failed to find Service Bus : $servicebusname , fully qualified namespace"
        throw
    }
}
function get-redisconnectionstring($redisPwd) {
    function find-ifempty($string) {
        if ([string]::IsNullOrEmpty($string)) {
            Write-Host "a string parameter was empty, review string bellow to verify `n redis,6379,password=$($redisPwd)"
            throw 
        }
    }
    try {
        find-ifempty $redisPwd
        $string = "redis,6379,password=$($redisPwd)"
        return $string
    }
    catch {
        throw
    }
}
function get-userassignedidentity($name) {
    try {
        $identity = Get-AzUserAssignedIdentity | Where-Object { $_.Name -eq $name }
        if ($identity.Length -gt 1) {
            Write-Host "Found more than 1 user assigned identity"
            throw
        }
        else {
            return $identity
        }
    }
    catch {
        Write-Error "Failed to find User Assigned Identity : $name"
        throw
    }
}

function get-ifEmpty($string, $purpose) {
    try {
        if ([string]::IsNullOrEmpty($string)) {
            Write-Host "The string was empty for : $purpose"
            throw 
        }
    }
    catch {
        Write-Error "The provided string was empty : $purpose"
        throw    
    }
}

Set-Item Env:\SuppressAzurePowerShellBreakingChangeWarnings "true"

Write-Host "Getting Service Bus fully qualified namespace"
$secretServiceBusFullyQualifiedNamespace = get-servicebusfullyqualifiednamespace -resourceGroupName $resourceGroupName
Write-Host "The Service Bus fully qualified namespace was successfully retrieved"

Write-Host "Getting Catalog Database connection secret"
$secretCalatogConnection = get-databaseconnectionstring -sqlServerHostname $catalogsqlServerHostname -databaseName $catalogdatabaseName -sqlUsername $catalogsqlUsername -sqlPwd $catalogsqlPwd
Write-Host "The Catalog Database connection secret was successfully retrieved"

Write-Host "Getting Messaging Database connection secret"
$secretMessagingConnection = get-databaseconnectionstring -sqlServerHostname $messagingsqlServerHostname -databaseName $messagingdatabaseName -sqlUsername $messagingsqlUsername -sqlPwd $messagingsqlPwd
Write-Host "The Messaging Database connection secret was successfully retrieved"

Write-Host "Getting Tenant UKS Database connection secret"
$secretTenantDatabaseConnectionUKS = get-databaseconnectionstring -sqlServerHostname $tenantsqlServerHostnameUKS -databaseName $tenantdatabaseNameUKS -sqlUsername $tenantsqlUsernameUKS -sqlPwd $tenantsqlPwdUKS
Write-Host "The Tenant Database connection secret was successfully retrieved"

Write-Host "Getting Redis connection secret"
$secretRedisConnection = get-redisconnectionstring -redisPwd $secretRedisSecret
Write-Host "The Redis connection secret was successfully retrieved"

Write-Host "Getting User Assigned Identity"
$secretUserAssignedIdentity = get-userassignedidentity -name $userAssignedIdentity
Write-Host "The User Assigned Identity was successfully retrieved"

if ($skipRegions -eq "false") {
    if ($skipRegionEUW -eq "false") {
        Write-Host "Getting Tenant EUW Database connection secret"
        $secretTenantDatabaseConnectionEUW = get-databaseconnectionstring -sqlServerHostname $tenantsqlServerHostnameEUW -databaseName $tenantdatabaseNameEUW -sqlUsername $tenantsqlUsernameEUW -sqlPwd $tenantsqlPwdEUW
        Write-Host "The Tenant Database connection secret was successfully retrieved"
    }
    if ($skipRegionUSE -eq "false") {	
        Write-Host "Getting Tenant USE Database connection secret"
        $secretTenantDatabaseConnectionUSE = get-databaseconnectionstring -sqlServerHostname $tenantsqlServerHostnameUSE -databaseName $tenantdatabaseNameUSE -sqlUsername $tenantsqlUsernameUSE -sqlPwd $tenantsqlPwdUSE
        Write-Host "The Tenant Database connection secret was successfully retrieved"
    }
    if ($skipRegionAUE -eq "false") {	
        Write-Host "Getting Tenant AUE Database connection secret"
        $secretTenantDatabaseConnectionAUE = get-databaseconnectionstring -sqlServerHostname $tenantsqlServerHostnameAUE -databaseName $tenantdatabaseNameAUE -sqlUsername $tenantsqlUsernameAUE -sqlPwd $tenantsqlPwdAUE
        Write-Host "The Tenant Database connection secret was successfully retrieved"
    }
}

Write-Host "Getting Google Client ID secret"
get-ifEmpty -string $googleClientId -purpose "Google ID Secret"
Write-Host "The Google Client ID secret was successfully retrieved"

Write-Host "Getting Google Client Secret"
get-ifEmpty -string $googleClientSecret -purpose "Google Secret"
Write-Host "The Google Client secret was successfully retrieved"

Write-Host "Getting LinkedIn Client ID secret"
get-ifEmpty -string $linkedInClientId -purpose "LinkedIn ID Secret"
Write-Host "The LinkedIn Client ID secret was successfully retrieved"

Write-Host "Getting LinkedIn Client secret"
get-ifEmpty -string $linkedInClientSecret -purpose "LinkedIn Secret"
Write-Host "The LinkedIn Client secret was successfully retrieved"

Write-Host "Getting Microsoft Client ID secret"
get-ifEmpty -string $microsoftClientId -purpose "Microsoft Client ID Secret"
Write-Host "The Microsoft Client ID secret was successfully retrieved"

Write-Host "Getting Microsoft Client secret"
get-ifEmpty -string $microsoftClientSecret -purpose "Microsoft Client Secret"
Write-Host "The Microsoft Client secret was successfully retrieved"

Write-Host "Getting B2C Client ID secret"
get-ifEmpty -string $b2cClientId -purpose "B2C Client ID Secret"
Write-Host "The B2C Client ID secret was successfully retrieved"

Write-Host "Getting B2C Client secret"
get-ifEmpty -string $b2cClientSecret -purpose "B2C Client Secret"
Write-Host "The B2C Client secret was successfully retrieved"

Write-Host "Getting B2C Tenant"
get-ifEmpty -string $b2cTenant -purpose "B2C Tenant"
Write-Host "The B2C Tenant was successfully retrieved"

$secretMap = @{
    $secretDatabaseCatalog                     = $secretCalatogConnection
    $secretMessagingDatabase                   = $secretMessagingConnection
    $secretServiceBusNamespace                 = $secretServiceBusFullyQualifiedNamespace
    $secretTenantDatabaseUKS                   = $secretTenantDatabaseConnectionUKS
    $secretSmtpPassword                        = $SmtpPassword
    $secretSmtpUsername                        = $SmtpUsername
    $secretGoogleClientID                      = $googleClientId
    $secretGoogleClientSecret                  = $googleClientSecret
    $secretLinkedInClientID                    = $linkedInClientId
    $secretLinkedInclientSecret                = $linkedInClientSecret
    $secretMicrosoftClientID                   = $microsoftClientId
    $secretMicrosfotClientSecret               = $microsoftClientSecret
    $secretB2cClientID                         = $b2cClientId
    $secretB2cClientSecret                     = $b2cClientSecret
    $secretB2cTenant                           = $b2cTenant
    $secretRedis                               = $secretRedisConnection
    $secretDatabasePassword                    = $DatabasePassword
    $secretDatabaseUsername                    = $DatabaseUsername
    $secretSnowflakePassword                   = $SnowflakePassword
    $secretSnowflakeUsername                   = $SnowflakeUsername
    $secretUserAssignedIdentityClientID        = $secretUserAssignedIdentity.ClientID
    $secretTermsAndConditionsSigningPassword   = $termsAndConditionsSigningPassword
    $secretLearningJourneyApiPassword          = $learningJourneyApiPassword
    $secretLearningJourneyExternalStrataApiKey = $learningJourneyExternalStrataApiKey
}

if ($skipRegions -eq "false") {
    if ($skipRegionEUW -eq "false") {
        $secretMap.Add($secretTenantDatabaseEUW, $secretTenantDatabaseConnectionEUW)
    }
    if ($skipRegionUSE -eq "false") {
        $secretMap.Add($secretTenantDatabaseUSE, $secretTenantDatabaseConnectionUSE)
    }
    if ($skipRegionAUE -eq "false") {
        $secretMap.Add($secretTenantDatabaseAUE, $secretTenantDatabaseConnectionAUE)
    }
}

if ($addDuendeLicenseKey -eq "true") {
    $secretMap.Add($secretDuendeLicenseKey, $DuendeLicenseKey)
}

try {
    $keyVault = Get-AzKeyVault | Where-Object { $_.ResourceGroupName -like $resourceGroupName }
    if ([string]::IsNullOrEmpty($keyVault)) {
        Write-Host "Couldn't find KeyVault : `"$vaultName`" in Azure Subscription"
        throw
    }
    if ($keyVault.Length -gt 1) {
        Write-Host "Found more than 1 keyvault in ResourceGroup"
        throw
    }
}
catch {
    throw
}

try {
    foreach ($key in $secretMap.Keys) {
        #Write-Host "Would update key: $key `n with secret value: $($secretMap.Item($key))"
        $Secret = ConvertTo-SecureString -String $secretMap.Item($key) -AsPlainText -Force

        if ($keyvaultsecret = Get-AzKeyVaultSecret -VaultName $keyVault.VaultName -Name $key) {
            $settingkeyvault = $keyvaultsecret | Set-AzKeyVaultSecret -SecretValue $Secret
            Write-Host "secret : $key , was successfully updated in keyVault : $($keyVault.VaultName)"
        }
        else {
            Set-AzKeyVaultSecret -SecretValue $Secret -VaultName $keyVault.VaultName -Name $key
            Write-Host "secret : $key , was successfully created in keyVault : $($keyVault.VaultName)"
        }
    }
}
catch {
    Write-Host "secret : $key , was not created in keyVault : $($keyVault.VaultName)"
    Write-Error "Something went wrong while creating secrets, could be that secrets are deleted in soft delete state"
    throw
}

if ($addCertificate -eq "true") {
    ##Adding Certificate to keyvault ##
    Write-Host "Adding certificate to KeyVault"
    try {
        Write-Host "Creating certificate policy"
        $CertPolicy = New-AzKeyVaultCertificatePolicy -SecretContentType "application/x-pkcs12" -SubjectName "CN=CLIGetDefaultPolicy" -IssuerName "Self" -ValidityInMonths 60 -ReuseKeyOnRenewal -RenewAtNumberOfDaysBeforeExpiry 90
        Write-Host "Creating certificate: YSCQ-Certificate, in key vault: $($keyVault.VaultName)" 
        Add-AzKeyVaultCertificate -VaultName $keyVault.VaultName -Name $CertificateName -CertificatePolicy $CertPolicy
    }
    catch {
        Write-Error "Something went wrong while adding the certificate, might be permissions error"
        throw
    }
}