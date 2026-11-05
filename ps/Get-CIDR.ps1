<#
  .NAME: Get-CIDR.ps1
  .Author: CoPilot and Harald Hauknes
  .Synopsis: Get information about a CIDR subnet and test IP membership.
  .Description:
    This script takes a CIDR notation (e.g., 192.168.1.0/24) and displays information about the subnet.
    It calculates the network address, broadcast address, subnet mask, first and last usable IP addresses, total number of addresses, and usable hosts.
    Additionally, it can test if a specific IP address falls within the given CIDR range.
  Usage:
  .Syntax .\Get-CIDR.ps1 -CIDR "
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string]$CIDR,

    [Parameter(Mandatory=$false)]
    [string]$TestIP
)

function ConvertTo-UInt32 {
    param([string]$IP)

    $bytes = [System.Net.IPAddress]::Parse($IP).GetAddressBytes()
    [Array]::Reverse($bytes)
    return [BitConverter]::ToUInt32($bytes, 0)
}

function ConvertFrom-UInt32 {
    param([uint32]$Value)

    $bytes = [BitConverter]::GetBytes($Value)
    [Array]::Reverse($bytes)
    return ([System.Net.IPAddress]::new($bytes)).ToString()
}

# Parse CIDR
$parts = $CIDR.Split('/')
if ($parts.Count -ne 2) {
    throw "Invalid CIDR format: '$CIDR'. Example: '146.213.8.0/21'"
}

$networkIP = $parts[0]
$prefix = [int]$parts[1]

if ($prefix -lt 0 -or $prefix -gt 32) {
    throw "Prefix length must be between 0 and 32."
}

# Calculate subnet mask
if ($prefix -eq 0) {
    $mask = [uint32]0
}
else {
    $mask = ([uint32]::MaxValue) -shr (32 - $prefix) -shl (32 - $prefix)
}

$networkUInt = (ConvertTo-UInt32 $networkIP) -band $mask
$broadcastUInt = $networkUInt -bor (-bnot $mask)

$totalIPs = [math]::Pow(2, (32 - $prefix))

$networkAddress = ConvertFrom-UInt32 $networkUInt
$broadcastAddress = ConvertFrom-UInt32 ([uint32]$broadcastUInt)
$subnetMask = ConvertFrom-UInt32 $mask

# First/Last usable host
if ($prefix -ge 31) {
    $firstHost = $networkAddress
    $lastHost = $broadcastAddress
    $usableHosts = $totalIPs
}
else {
    $firstHost = ConvertFrom-UInt32 ($networkUInt + 1)
    $lastHost = ConvertFrom-UInt32 ([uint32]$broadcastUInt - 1)
    $usableHosts = $totalIPs - 2
}

#Write-Host ""
Write-Host "CIDR Information" -ForegroundColor Cyan
Write-Host "----------------"
Write-Host ("CIDR            : {0}" -f $CIDR)
Write-Host ("Network Address : {0}" -f $networkAddress)
Write-Host ("Broadcast Addr  : {0}" -f $broadcastAddress)
Write-Host ("Subnet Mask     : {0}" -f $subnetMask)
Write-Host ("First Usable IP : {0}" -f $firstHost)
Write-Host ("Last Usable IP  : {0}" -f $lastHost)
Write-Host ("Total Addresses : {0:N0}" -f $totalIPs)
#if ($Verbose) {
Write-Verbose ("Prefix Length   : /{0}" -f $prefix)
Write-Verbose ("Usable Hosts    : {0:N0}" -f $usableHosts)
#}

if ($TestIP) {

    try {
        $testUInt = ConvertTo-UInt32 $TestIP

        $inRange = (
            ($testUInt -ge $networkUInt) -and
            ($testUInt -le [uint32]$broadcastUInt)
        )

        Write-Host ""
        Write-Host "Membership Test" -ForegroundColor Cyan
        Write-Host "---------------"

        if ($inRange) {
            Write-Host "$TestIP is inside $CIDR" -ForegroundColor Green
            exit 0
        }
        else {
            Write-Host "$TestIP is NOT inside $CIDR" -ForegroundColor Red
            exit 1
        }
    }
    catch {
        Write-Error "Invalid test IP address: $TestIP"
    }
}