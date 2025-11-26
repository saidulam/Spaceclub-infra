Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

choco install azure-cli -y

choco install azure-kubelogin -y

choco install kubernetes-cli -y

choco install git -y

choco install kubernetes-helm -y

choco install powershell-core -y

choco install nodejs-lts -y

choco install putty -y

choco install 7zip -y

choco install dotnet-7.0-sdk -y

choco install dotnet-8.0-sdk -y

choco install velero -y

choco install microsoft-edge -y

choco install nvm -y

# Install https://aka.ms/dacfx-msi

# Download https://github.com/GoEddie/DeploymentContributorFilterer/releases/download/1.5.0/AgileSqlClub.SqlPackageFilter.1.5.0-net4.8.zip
# Unzip to C:\Program Files\Microsoft SQL Server\160\DAC\bin\

Install-PackageProvider NuGet -Force
Set-PSRepository PSGallery -InstallationPolicy Trusted
Install-Module SQLServer -Repository PSGallery
Install-Module Az -Repository PSGallery
Install-Module ThreadJob -Repository PSGallery
Install-Module PowerShellGet -Repository PSGallery -Force

# DNS Server (Forwarder) for P2S VPN connections
Install-WindowsFeature -Name DNS,RSAT-DNS-Server,Telnet-Client
Set-DnsServerForwarder -IPAddress "168.63.129.16"

Add-DnsClientNrptRule -Namespace ".privatelink.uksouth.azmk8s.io" -NameServers "168.63.129.16"
Add-DnsClientNrptRule -Namespace ".privatelink.ukwest.azmk8s.io" -NameServers "168.63.129.16"
Add-DnsClientNrptRule -Namespace ".privatelink.westeurope.azmk8s.io" -NameServers "168.63.129.16"
Add-DnsClientNrptRule -Namespace ".privatelink.eastus2.azmk8s.io" -NameServers "168.63.129.16"
Add-DnsClientNrptRule -Namespace ".privatelink.australiaeast.azmk8s.io" -NameServers "168.63.129.16"
Add-DnsClientNrptRule -Namespace ".privatelink.database.windows.net" -NameServers "168.63.129.16"
Add-DnsClientNrptRule -Namespace ".privatelink.vaultcore.azure.net" -NameServers "168.63.129.16"

# Security improvements (required by Accenture):
# - Automatic steps:
New-LocalGroup -Name "wuc.siem.log"
New-LocalGroup -Name "wuc.siem.logs"
New-LocalGroup -Name "wuc.siem.logs2"
Get-Service -DisplayName "Telephony" | Set-Service -StartupType Disabled
Get-Service -DisplayName "Windows Camera Frame Server" | Set-Service -StartupType Disabled
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v LmCompatibilityLevel /t REG_DWORD /d 5 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v UseMachineID /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RestrictAnonymous /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v SCENoApplyLegacyAuditPolicy /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPL /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" /v NTLMMinServerSec /t REG_DWORD /d 537395200 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" /v NTLMMinClientSec /t REG_DWORD /d 537395200 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager" /v SafeDllSearchMode /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LDAP" /v LDAPClientIntegrity /t REG_DWORD /d 2 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\HTTP\Parameters" /v EnableHttp2TIs /t REG_DWORD /d 0 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\HTTP\Parameters" /v EnableHttp2Cleartext /t REG_DWORD /d 0 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\RasMan\Parameters" /v DisableSavePassword /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" /v RequireSecuritySignature /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\WinHttpAutoProxySvc" /v Start /t REG_DWORD /d 4 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v ConsentPromptBehaviorUser /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v FilterAdministratorToken /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v InactivityTimeoutSecs /t REG_DWORD /d 600 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v MaxDevicePasswordFailedAttempts /t REG_DWORD /d 6 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v NoConnectedUser /t REG_DWORD /d 3 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v DontDisplayLastUserName /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v MSAOptional /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v LegalNoticeCaption /t REG_SZ /d "Company Security Advisory Warning" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v LegalNoticeText /t REG_SZ /d "This system is the property of Accenture, and is to be used in accordance with applicable Accenture Policies. Unauthorized access or activity is a violation of Accenture Policies and may be a violation of law. Use of this system constitutes consent to monitoring or unauthorized use, in accordance with Accenture Policies, local laws, and regulations. Unauthorized use may result in penalties including, but not limited to, reprimand, dismissal, financial penalties and legal action." /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit" /v ProcessCreationIncludeCmdLine_Enabled /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\CredSSP\Parameters" /v AllowEncryptionOracle /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoDriveTypeAutoRun /t REG_DWORD /d 255 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\CredUI" /v EnumerateAdministrators /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Microsoft\Cryptography\Wintrust\Config" /v EnableCertPaddingCheck /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Wow6432Node\Microsoft\Cryptography\Wintrust\Config" /v EnableCertPaddingCheck /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v ScRemoveOption /t REG_SZ /d 2 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v CachedLogonsCount /t REG_SZ /d 0 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v PasswordExpiryWarning /t REG_DWORD /d 7 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CredUI" /v DisablePasswordReveal /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v BlockUserFromShowingAccountDetailsOnSignin /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v EnableCdp /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v DontDisplayNetworkSelectionUI /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v DisableLockScreenAppNotifications /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v DontEnumerateConnectedUsers /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\EventLog\System" /v MaxSize /d 98304 /t REG_DWORD /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\EventLog\Security" /v MaxSize /d 196608 /t REG_DWORD /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\EventLog\Application" /v MaxSize /d 98304 /t REG_DWORD /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated /d 0 /t REG_DWORD /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v DoNotShowFeedbackNotifications /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v MinEncryptionLevel /t REG_DWORD /d 3 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" /v EnableMulticast /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v UserAuthentication /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v SecurityLayer /t REG_DWORD /d 2 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v fEncryptRPCTraffic /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v fPromptForPassword /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v DisablePasswordSaving /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WinRM\Client" /v AllowDigest /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WinRM\Service" /v DisableRunAs /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Network Connections" /v NC_StdDomainUserSetLocation /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Network Connections" /v NC_ShowSharedAccessUI /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Network Connections" /v NC_AllowNetBridge_NLA /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v DisableFileSyncNGSC /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\App and Browser protection" /v DisallowExploitProtectionOverride /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\NetworkProvider\HardenedPaths" /v "\\*\NETLOGON" /t REG_SZ /d "RequireMutualAuthentication=1, RequireIntegrity=1" /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\NetworkProvider\HardenedPaths" /v "\\*\SYSVOL" /t REG_SZ /d "RequireMutualAuthentication=1, RequireIntegrity=1" /f
auditpol /set /subcategory:"Group Membership" /success:enable /failure:disable
auditpol /set /subcategory:"SAM" /success:enable /failure:enable
auditpol /set /subcategory:"Registry" /success:enable /failure:enable
auditpol /set /subcategory:"File Share" /success:enable /failure:enable
auditpol /set /subcategory:"Kernel Object" /success:enable /failure:enable
auditpol /set /subcategory:"Special Logon" /success:enable /failure:enable
auditpol /set /subcategory:"Application Generated" /success:enable /failure:enable
auditpol /set /subcategory:"Credential Validation" /success:enable /failure:enable
auditpol /set /subcategory:"Certification Services" /success:enable /failure:enable
auditpol /set /subcategory:"Sensitive Privilege Use" /success:enable /failure:enable
auditpol /set /subcategory:"Security State Change" /success:enable /failure:enable
auditpol /set /subcategory:"Other Logon/Logoff Events" /success:enable /failure:enable
auditpol /set /subcategory:"Other Account Logon Events" /success:enable /failure:enable
auditpol /set /subcategory:"Authentication Policy Change" /success:enable /failure:enable
net accounts /minpwlen:8
net accounts /uniquepw:24
net accounts /lockoutduration:30
net accounts /lockoutthreshold:6
net accounts /lockoutwindow:30
wmic useraccount where 'Name="Guest"' rename '!NoUseGuest!'
# - Manual steps:
#   Install Microsoft Defender for Endpoint (https://in.accenture.com/protectingaccenture/is-to-operations/compliance/security-tools-not-installed-and-working/mde-windows-installation/)
#   Install Tanium Client (https://ts.accenture.com/:f:/r/sites/SOCTools-TaniumforServers/Shared%20Documents/End%20User%20Documentation%20SRV/Tanium%20for%20Server%20Files)
#   Install Qualys Agent (https://ts.accenture.com/sites/Information_Security2/Protecting%20Accenture/Shared%20Documents/Forms/AllItems.aspx?FolderCTID=0x0120000711558DC39CB848804EDD2E969DA2ED&id=%2Fsites%2FInformation_Security2%2FProtecting%20Accenture%2FShared%20Documents%2FISTO%20Operations%2FCompliance%20Support%20Site%2FTools%2FQualys)
#   Install Splunk Universal Forwarder (https://ts.accenture.com/:w:/s/SplunkSIEM/EQrRjLV6Xk5NiHLWCwqUt0oBiUQ45bD1KVh69UbBuBQ6VQ?e=24WdwN)
#
#   Local Security Policy: "Security Settings\Local Policies\User Rights Assignment\Access this computer from the network" = [Authenticated Users]
#   Local Security Policy: "Security Settings\Local Policies\User Rights Assignment\Allow log on locally" = [Administrators]
#   Local Security Policy: "Security Settings\Local Policies\User Rights Assignment\Bypass traverse checking" = [Administrators, Authenticated Users, Backup Operators, Local Service, Network Service]
#   Local Security Policy: "Security Settings\Local Policies\User Rights Assignment\Increase scheduling priority" = [Administrators]
#   Local Security Policy: "Security Settings\Local Policies\User Rights Assignment\Profile system performance" = [Administrators]
#   Local Security Policy: "Security Settings\Local Policies\User Rights Assignment\Manage auditing and security log" = [Administrators, wuc.siem.log, wuc.siem.logs, wuc.siem.logs2]
#   Local Security Policy: "Security Settings\Local Policies\User Rights Assignment\Back up files and directories" = [Administrators, Backup Operators]
#   Local Group Policy:    "Computer Configuration\Administrative Templates\Network\Windows Connection Manager\Minimize the number of simultaneous connections to the Internet or a Windows Domain" = [Enabled: 3 = Prevent Wi-Fi when on Ethernet]
Add-LocalGroupMember -Group "wuc.siem.logs" -Member "NT SERVICE\SplunkForwarder"
Add-LocalGroupMember -Group "Backup Operators" -Member "NT SERVICE\SplunkForwarder"

Restart-Computer
