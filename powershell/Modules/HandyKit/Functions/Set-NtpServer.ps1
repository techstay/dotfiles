function Set-NtpServer {
    <#
    .SYNOPSIS
        Configures the Windows system NTP time server.
    .DESCRIPTION
        Sets the system NTP server to Microsoft, NTSC (National Time Service Center), Aliyun, or Apple.
    .PARAMETER Default
        Uses the default Microsoft time server (time.windows.com).
    .PARAMETER Ntsc
        Uses the National Time Service Center time server (ntp.ntsc.ac.cn).
    .PARAMETER Aliyun
        Uses the Aliyun time server (time.pool.aliyun.com).
    .PARAMETER Apple
        Uses the Apple time server (time.apple.com).
    .EXAMPLE
        Set-NtpServer -Ntsc
    #>
    [CmdletBinding(DefaultParameterSetName = 'Default')]
    param(
        [Parameter(ParameterSetName = 'Default')]
        [switch]$Default,

        [Parameter(ParameterSetName = 'Ntsc')]
        [switch]$Ntsc,

        [Parameter(ParameterSetName = 'Aliyun')]
        [switch]$Aliyun,

        [Parameter(ParameterSetName = 'Apple')]
        [switch]$Apple
    )

    Push-Location 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DateTime\Servers'
    try {
        if (-not (Get-ItemProperty -Path . -Name '3' -ErrorAction SilentlyContinue)) {
            New-ItemProperty -Path . -Name '3' -Value 'ntp.ntsc.ac.cn' -PropertyType String | Out-Null
        }
        if (-not (Get-ItemProperty -Path . -Name '4' -ErrorAction SilentlyContinue)) {
            New-ItemProperty -Path . -Name '4' -Value 'time.pool.aliyun.com' -PropertyType String | Out-Null
        }
        if (-not (Get-ItemProperty -Path . -Name '5' -ErrorAction SilentlyContinue)) {
            New-ItemProperty -Path . -Name '5' -Value 'time.apple.com' -PropertyType String | Out-Null
        }

        if ($Default) {
            Set-ItemProperty -Path . -Name '(default)' -Value '1'
        } elseif ($Ntsc) {
            Set-ItemProperty -Path . -Name '(default)' -Value '3'
        } elseif ($Aliyun) {
            Set-ItemProperty -Path . -Name '(default)' -Value '4'
        } elseif ($Apple) {
            Set-ItemProperty -Path . -Name '(default)' -Value '5'
        }
    } finally {
        Pop-Location
    }

    Restart-Service -Name w32time
    w32tm /resync /force
}
