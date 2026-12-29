<#
.SYNOPSIS
  Read-only network health check: gateway, DNS server, internet reachability and name resolution.
.DESCRIPTION
  Each check prints OK or FAIL with the time taken. It does not change any setting.
  Exit code is 0 when all checks pass and 1 when at least one fails.
.PARAMETER Gateway
  IP of the default gateway. If omitted, the first default route is used.
.PARAMETER DnsServer
  IP of the DNS server to test. If omitted, the first DNS server of the active adapter is used.
.PARAMETER PublicIp
  Public address used to test raw internet reachability.
.PARAMETER TestName
  Name resolved to test DNS.
.EXAMPLE
  .\Test-NetworkHealth.ps1 -Gateway 192.168.10.1 -DnsServer 192.168.10.2
#>
[CmdletBinding()]
param(
    [string]$Gateway,
    [string]$DnsServer,
    [string]$PublicIp = "1.1.1.1",
    [string]$TestName = "example.com"
)

if (-not $Gateway) {
    $Gateway = (Get-NetRoute -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue |
        Sort-Object RouteMetric | Select-Object -First 1).NextHop
}
if (-not $DnsServer) {
    $DnsServer = (Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object { $_.ServerAddresses } | Select-Object -First 1).ServerAddresses | Select-Object -First 1
}

$failed = 0
function Write-Result($name, $ok, $detail) {
    if ($ok) { Write-Host ("[ OK ] {0,-28} {1}" -f $name, $detail) -ForegroundColor Green }
    else     { Write-Host ("[FAIL] {0,-28} {1}" -f $name, $detail) -ForegroundColor Red; $script:failed++ }
}

function Test-Ping($target) {
    if (-not $target) { return @{ Ok = $false; Ms = $null } }
    $r = Test-Connection -ComputerName $target -Count 2 -ErrorAction SilentlyContinue
    if ($r) {
        $ms = ($r | ForEach-Object { if ($_.PSObject.Properties['ResponseTime']) { $_.ResponseTime } else { $_.Latency } } |
            Measure-Object -Average).Average
        return @{ Ok = $true; Ms = [math]::Round($ms) }
    }
    return @{ Ok = $false; Ms = $null }
}

Write-Host "Network health check - $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Cyan

$p = Test-Ping $Gateway
Write-Result "Gateway $Gateway" $p.Ok ($(if ($p.Ok) { "$($p.Ms) ms" } else { "no reply" }))

$p = Test-Ping $DnsServer
Write-Result "DNS server $DnsServer" $p.Ok ($(if ($p.Ok) { "$($p.Ms) ms" } else { "no reply" }))

$p = Test-Ping $PublicIp
Write-Result "Internet $PublicIp" $p.Ok ($(if ($p.Ok) { "$($p.Ms) ms" } else { "no reply" }))

try {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $dns = Resolve-DnsName -Name $TestName -Type A -ErrorAction Stop
    $sw.Stop()
    Write-Result "Resolve $TestName" $true ("{0} in {1} ms" -f ($dns | Where-Object IPAddress | Select-Object -First 1).IPAddress, $sw.ElapsedMilliseconds)
} catch {
    Write-Result "Resolve $TestName" $false $_.Exception.Message
}

if ($failed -eq 0) { Write-Host "All checks passed." -ForegroundColor Green; exit 0 }
else { Write-Host "$failed check(s) failed. See incident/network-down.md." -ForegroundColor Yellow; exit 1 }
