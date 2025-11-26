##Adding Certificate to keyvault ##
Write-Host "Adding certificate to KeyVault"
try {
    Write-Host "Creating certificate policy"
    $CertPolicy = New-AzKeyVaultCertificatePolicy -SecretContentType "application/x-pkcs12" -SubjectName "CN=CLIGetDefaultPolicy" -IssuerName "Self" -ValidityInMonths 60 -ReuseKeyOnRenewal -RenewAtNumberOfDaysBeforeExpiry 90
    Write-Host "Creating certificate: YSCQ-Certificate, in key vault: $($keyVault.VaultName)" 
    Add-AzKeyVaultCertificate -VaultName $keyVault.VaultName -Name $CertificateName -CertificatePolicy $CertPolicy
}
catch {
    Write-Error $_.Exception.Message
    throw
}