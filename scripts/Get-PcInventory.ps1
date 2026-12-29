<#
.SYNOPSIS
  Read-only inventory of the local PC, written to CSV.
.DESCRIPTION
  Collects computer name, OS, CPU, RAM, disks, IP addresses and last boot time.
  It does not change anything on the system. Works on Windows PowerShell 5.1 and PowerShell 7.
.PARAMETER OutFile
  CSV path. If the file exists, a new row is appended.
.EXAMPLE
  .\Get-PcInventory.ps1 -OutFile .\inventory.csv
#>
[CmdletBinding()]
param(
    [string]$OutFile = ".\inventory.csv"
)

$os   = Get-CimInstance -ClassName Win32_OperatingSystem
$cs   = Get-CimInstance -ClassName Win32_ComputerSystem
$bios = Get-CimInstance -ClassName Win32_BIOS
$cpu  = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1

$disks = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    "{0} {1}GB total / {2}GB free" -f $_.DeviceID, [math]::Round($_.Size / 1GB), [math]::Round($_.FreeSpace / 1GB)
}

$ips = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "IPEnabled=True" | ForEach-Object {
    $_.IPAddress | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}$' }
}

$row = [pscustomobject]@{
    Date        = (Get-Date).ToString("yyyy-MM-dd HH:mm")
    ComputerName = $env:COMPUTERNAME
    Manufacturer = $cs.Manufacturer
    Model        = $cs.Model
    Serial       = $bios.SerialNumber
    OS           = "{0} (build {1})" -f $os.Caption, $os.BuildNumber
    CPU          = $cpu.Name.Trim()
    RamGB        = [math]::Round($cs.TotalPhysicalMemory / 1GB)
    Disks        = ($disks -join "; ")
    IPv4         = ($ips -join "; ")
    LastBoot     = $os.LastBootUpTime.ToString("yyyy-MM-dd HH:mm")
}

$row | Export-Csv -Path $OutFile -Append -NoTypeInformation -Encoding UTF8
$row | Format-List
Write-Host "Saved to $OutFile"
