#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
Windows Server baseline. Run from elevated Windows PowerShell (powershell.exe).
Check: .\baseline.ps1
Apply: .\baseline.ps1 -Apply
No application roles, users, keys, passwords or recovery actions are configured.
#>
[CmdletBinding()]
param(
    [switch]$Apply,
    [ValidatePattern('^\d{1,3}(\.\d{1,3}){3}/\d{1,2}$')]
    [string]$ManagementSubnet = '192.168.1.0/24'
)
$ErrorActionPreference = 'Stop'
$script:Failures = 0
function Pass([string]$Message) { Write-Host "PASS  $Message" }
function Fail([string]$Message) {
    $script:Failures++
    Write-Host "FAIL  $Message"
}
function FollowUp([string]$Message) { Write-Host "CHECK $Message" }
function Check-Service([string]$Name) {
    $service = Get-CimInstance Win32_Service -Filter "Name='$Name'"
    if ($service -and $service.State -eq 'Running' -and $service.StartMode -eq 'Auto') {
        Pass "$Name running and automatic at boot"
    } else { Fail "$Name must be running with Automatic startup" }
}
try {
    $address, $prefix = $ManagementSubnet.Split('/')
    $parsed = [System.Net.IPAddress]::Parse($address)
    if ($parsed.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork -or [int]$prefix -gt 32) {
        throw 'ManagementSubnet must be an IPv4 CIDR network.'
    }
    $os = Get-CimInstance Win32_OperatingSystem
    if ($os.ProductType -eq 1 -or [int]$os.BuildNumber -lt 17763) {
        throw 'Use Windows Server 2019 or newer, including Windows Server 2022.'
    }
    $smRemoting = Join-Path $env:windir 'System32\Configure-SMRemoting.exe'
    if (-not (Test-Path $smRemoting)) { throw 'Server Manager remote-management utility is missing.' }
    $capability = Get-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0'
    if (-not $capability) { throw 'Windows OpenSSH Server capability is unavailable.' }

    if ($Apply) {
        if ($capability.State -ne 'Installed') {
            $result = Add-WindowsCapability -Online -Name $capability.Name
            if ($result.RestartNeeded) {
                FollowUp 'OpenSSH installation requires a reboot. Reboot deliberately, then rerun.'
                exit 1
            }
        }
        $sshd = Join-Path $env:windir 'System32\OpenSSH\sshd.exe'
        $sshConfig = Join-Path $env:ProgramData 'ssh\sshd_config'
        # Preserve custom SSH settings. On a new installation, first start creates defaults/host keys.
        if (Test-Path $sshConfig) {
            & $sshd -t
            if ($LASTEXITCODE -ne 0) { throw 'Existing SSH configuration invalid; left unchanged.' }
        }
        Set-Service sshd -StartupType Automatic
        Start-Service sshd
        & $smRemoting -enable
        if ($LASTEXITCODE -ne 0) { throw 'Server Manager remote-management configuration failed.' }
        Set-Service WinRM -StartupType Automatic
        Start-Service WinRM
        # Named baseline rules are repeatable. Existing Windows/GPO rules are preserved.
        foreach ($port in @(22, 5985)) {
            $name = "Homelab-Management-TCP-$port"
            if (Get-NetFirewallRule -Name $name -ErrorAction SilentlyContinue) {
                Set-NetFirewallRule -Name $name -Enabled True -Direction Inbound -Action Allow -Profile Domain,Private
                Get-NetFirewallRule -Name $name | Get-NetFirewallAddressFilter |
                    Set-NetFirewallAddressFilter -RemoteAddress $ManagementSubnet
            } else {
                New-NetFirewallRule -Name $name -DisplayName "Homelab management TCP $port" `
                    -Enabled True -Direction Inbound -Action Allow -Protocol TCP -LocalPort $port `
                    -Profile Domain,Private -RemoteAddress $ManagementSubnet | Out-Null
            }
        }
    }

    Write-Host "`nWindows Server baseline: $env:COMPUTERNAME ($($os.Caption))"
    $capability = Get-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0'
    if ($capability.State -eq 'Installed') { Pass 'OpenSSH Server installed' }
    else { Fail 'OpenSSH Server missing; run with -Apply to install' }
    Check-Service sshd
    Check-Service WinRM
    & $smRemoting -get
    if ($LASTEXITCODE -ne 0) { Fail 'Server Manager remote-management status command failed' }
    FollowUp 'Review the remote-management status printed above; successful command execution alone does not mean enabled.'

    $sshd = Join-Path $env:windir 'System32\OpenSSH\sshd.exe'
    if (Test-Path $sshd) {
        & $sshd -t
        if ($LASTEXITCODE -eq 0) { Pass 'SSH configuration valid' } else { Fail 'SSH configuration invalid' }
    } else { Fail 'sshd executable missing' }
    foreach ($port in @(22, 5985)) {
        $listeners = @(Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue)
        if ($listeners.Count -gt 0) { Pass "TCP $port listening" } else { Fail "TCP $port not listening" }
    }
    try { Test-WSMan -ComputerName localhost -ErrorAction Stop | Out-Null; Pass 'Local WinRM responds' }
    catch { Fail "Local WinRM check failed: $($_.Exception.Message)" }
    Get-NetConnectionProfile | Select-Object InterfaceAlias, NetworkCategory | Format-Table -AutoSize
    FollowUp 'Management firewall rules added here apply to Domain/Private profiles, not Public.'
    FollowUp 'Review effective firewall/GPO rules: built-in SSH/WinRM rules may allow broader access than the baseline rules.'
    FollowUp 'From your management computer: verify SSH login, then add this server to Server Manager and refresh it.'
    FollowUp 'Configure SSH public keys and ACLs separately; users, keys and authentication settings were preserved.'
    FollowUp 'Server Manager is a GUI, not a boot service. WinRM and SSH start at boot; open Server Manager after sign-in on a desktop or management computer.'
    FollowUp 'After an agreed reboot, rerun this check to verify boot startup. No reboot is performed here.'
    Write-Host "`nResult: $script:Failures failed local checks. Remote access still requires verification."
    if ($script:Failures -gt 0) { exit 1 }
    exit 0
} catch {
    Write-Error "Baseline stopped: $($_.Exception.Message). Review any partial apply changes." -ErrorAction Continue
    exit 2
}
