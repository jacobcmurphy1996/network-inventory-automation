# Self-contained PowerShell 7 lab. All inputs are synthetic.
param([switch]$Verify)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$script:passed = 0

function Confirm-Test([bool]$Ok, [string]$Name) {
    if (!$Ok) { throw "Failed check: $Name" }
    $script:passed++
}

function Confirm-Rejection([scriptblock]$Case, [string]$Expected) {
    $message = ''
    try { $null = & $Case } catch { $message = $_.Exception.Message }
    Confirm-Test ($message -ceq $Expected) $Expected
}

function Get-MockInventory($Responses) {
    $items = @{}
    foreach ($response in $Responses) {
        if ($response.tls -isnot [bool] -or !$response.tls) { throw 'Untrusted controller' }
        switch ($response.provider) {
            'Meraki' { $records = @($response.devices) }
            'UniFi'  { $records = @($response.data) }
            default  { throw 'Unknown controller' }
        }
        foreach ($record in $records) {
            if ($response.provider -eq 'Meraki') {
                $serial = $record.serial
                $site = $record.networkId
            } else {
                $serial = $record.mac
                $site = $record.site_id
            }
            if (!$serial -or !$site) { throw 'Incomplete inventory record' }
            $id = "$($response.provider)/$serial"
            if ($items.ContainsKey($id) -and $items[$id].Site -ne $site) { throw 'Conflicting site' }
            $items[$id] = [pscustomobject]@{Controller=$response.provider; Device=$serial; Site=$site}
        }
    }
    $items.Values | Sort-Object Controller, Device
}

$first = @{provider='Meraki';tls=$true;devices=@(@{serial='demo-01';networkId='north'})}
$second = @{provider='UniFi';tls=$true;data=@(@{mac='02:00:00:00:00:01';site_id='south'})}
$result = @(Get-MockInventory @($first,$second,$first))
if ($Verify) {
    Confirm-Test ($result.Count -eq 2) 'repeat inventory collapsed'
    Confirm-Test ($result[0].Site -eq 'north' -and $result[1].Site -eq 'south') 'provider field mapping'
    foreach ($provider in @('Meraki','UniFi')) {
        Confirm-Rejection { Get-MockInventory @($first,@{provider=$provider;tls=$false}) } 'Untrusted controller'
    }
    Confirm-Rejection { Get-MockInventory @(@{provider='Meraki';tls='false'}) } 'Untrusted controller'
    Confirm-Rejection { Get-MockInventory @(@{provider='other';tls=$true}) } 'Unknown controller'
    Confirm-Rejection { Get-MockInventory @($first,@{provider='Meraki';tls=$true;devices=@(@{serial='demo-01';networkId='other'})}) } 'Conflicting site'
}
if ($Verify) { "PASS $script:passed checks" } else { $result }
