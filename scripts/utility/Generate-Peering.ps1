# Script for generation of peerings between VNETs for YSCQ
# Describe site as follows:
# region  - three letter symbol of region
# rg      - resource group (terraform resource) of VNET in that region
# network - VNET (terraform resource) of VNET in that region
# output is peering.tf file with full mesh peerings between those VNETs

$regions = @(
    [PSCustomObject]@{region = 'uks'; rg = 'rguk'; network = 'network_uk'}
    [PSCustomObject]@{region = 'ukw'; rg = 'rgukdr'; network = 'network_uk_dr'}
    [PSCustomObject]@{region = 'euw'; rg = 'rgeu'; network = 'network_eu'}
    [PSCustomObject]@{region = 'eun'; rg = 'rgeudr'; network = 'network_eu_dr'}
    [PSCustomObject]@{region = 'use'; rg = 'rgus'; network = 'network_us'}
    [PSCustomObject]@{region = 'usc'; rg = 'rgusdr'; network = 'network_us_dr'}
    [PSCustomObject]@{region = 'aue'; rg = 'rgau'; network = 'network_au'}
    [PSCustomObject]@{region = 'aus'; rg = 'rgaudr'; network = 'network_au_dr'}
)

$file = "# Network peering"
$i = 0

foreach ($local in $regions) {
    $j = 0
    foreach ($remote in $regions) {
            
            if (($remote.region -ne $local.region) -and ($j -lt $regions.Count)) {
            $peer = "peering_" + $local.region + "_" + $remote.region
            $peering_name = $local.region + "-to-" + $remote.region
            $resource_group_name = "azurerm_resource_group." + $local.rg + ".name"
            $virtual_network_name = "module." + $local.network + ".vnet_name"
            $remote_virtual_network_id = "module." + $remote.network + ".vnet_id"

$output = @"

module "$peer" {
    source = "../modules/peer"
    peering_name                 = "$peering_name"
    resource_group_name          = $resource_group_name
    virtual_network_name         = $virtual_network_name 
    remote_virtual_network_id    = $remote_virtual_network_id
}

"@
            $file = $file + $output
            $j=$j+1
        }

    }
    $i=$i+1
}
$file  | Out-Host
$file  | Out-File -FilePath .\peering.tf -Encoding utf8