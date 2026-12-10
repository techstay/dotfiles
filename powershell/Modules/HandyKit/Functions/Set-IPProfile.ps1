function Set-IPConfig {
    <#
    .SYNOPSIS
        Configures IPv4 address, subnet, default gateway, and DNS servers on an adapter.
    .DESCRIPTION
        Configures static or DHCP network settings on the specified or default active Ethernet adapter.
    .PARAMETER IPAddress
        Static IPv4 address to set. If omitted, the adapter is switched to DHCP.
    .PARAMETER PrefixLength
        Subnet prefix length (CIDR). Defaults to 24 (255.255.255.0).
    .PARAMETER Gateway
        Default IPv4 gateway address.
    .PARAMETER DNSServers
        List of IPv4 DNS server addresses.
    .PARAMETER IPv6DNSServers
        List of IPv6 DNS server addresses.
    .PARAMETER Interface
        Specific network adapter alias. If omitted, uses the active physical Ethernet adapter.
    .EXAMPLE
        Set-IPConfig -IPAddress '10.0.0.100' -Gateway '10.0.0.1' -DNSServers '10.0.0.1'
    .EXAMPLE
        Set-IPConfig  # Resets to DHCP
    #>
    [CmdletBinding()]
    param (
        [string]$IPAddress,
        [int]$PrefixLength = 24,
        [string]$Gateway,
        [Alias('DNS')]
        [string[]]$DNSServers,
        [Alias('IPv6DNS')]
        [string[]]$IPv6DNSServers,
        [string]$Interface
    )

    function Get-CompactIPConfig {
        param (
            [int]$Index,
            [string[]]$DnsDisplay,
            [string[]]$IPv6DnsDisplay
        )
        $cfg = Get-NetIPConfiguration -InterfaceIndex $Index
        $addr = Get-NetIPAddress -InterfaceIndex $Index -AddressFamily IPv4 -ErrorAction SilentlyContinue |
            Select-Object -First 1

        $dnsOut = @($DnsDisplay) | Where-Object { $_ -and $_.Trim() -ne '' }
        $dns6Out = @($IPv6DnsDisplay) | Where-Object { $_ -and $_.Trim() -ne '' }

        [PSCustomObject]@{
            InterfaceAlias = $cfg.InterfaceAlias
            IPAddress      = if ($addr) { $addr.IPAddress } else { $null }
            Gateway        = if ($cfg.IPv4DefaultGateway) { $cfg.IPv4DefaultGateway.NextHop } else { $null }
            DnsServers     = $dnsOut
            IPv6DnsServers = $dns6Out
        }
    }

    if ([string]::IsNullOrWhiteSpace($Interface)) {
        $adapter = (Get-NetAdapter -Physical -ErrorAction SilentlyContinue |
            Where-Object { $_.Status -eq 'Up' -and $_.InterfaceAlias -match '^(Ethernet|以太网)' } |
            Select-Object -First 1)

        if (-not $adapter) {
            $adapter = (Get-NetAdapter -Physical -ErrorAction SilentlyContinue |
                Where-Object { $_.Status -eq 'Up' } |
                Select-Object -First 1)
        }

        if (-not $adapter) {
            Write-Error 'No active physical network adapter found.'
            return
        }
    } else {
        $adapter = Get-NetAdapter -InterfaceAlias $Interface -ErrorAction Stop
        if (-not $adapter) {
            Write-Error "Interface '$Interface' not found."
            return
        }
    }

    $ifIndex = $adapter.InterfaceIndex
    $isDhcpRequest = [string]::IsNullOrWhiteSpace($IPAddress)

    if ($isDhcpRequest) {
        Set-NetIPInterface -InterfaceIndex $ifIndex -Dhcp Enabled -ErrorAction Stop
        Set-DnsClientServerAddress -InterfaceIndex $ifIndex -ResetServerAddresses -ErrorAction Stop
        & netsh interface ipv6 set dnsservers name="$($adapter.InterfaceAlias)" source=dhcp | Out-Null
        & ipconfig /flushdns | Out-Null

        return Get-CompactIPConfig -Index $ifIndex -DnsDisplay @() -IPv6DnsDisplay @()
    }

    Get-NetIPAddress -InterfaceIndex $ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Remove-NetIPAddress -Confirm:$false -ErrorAction SilentlyContinue |
        Out-Null

    Get-NetRoute -InterfaceIndex $ifIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
        Remove-NetRoute -Confirm:$false -ErrorAction SilentlyContinue |
        Out-Null

    New-NetIPAddress -InterfaceIndex $ifIndex -IPAddress $IPAddress -PrefixLength $PrefixLength -DefaultGateway $Gateway -ErrorAction Stop |
        Out-Null

    if ($DNSServers -and $DNSServers.Count -gt 0) {
        Set-DnsClientServerAddress -InterfaceIndex $ifIndex -ServerAddresses $DNSServers -ErrorAction Stop
    }

    if ($IPv6DNSServers -and $IPv6DNSServers.Count -gt 0) {
        & netsh interface ipv6 set dnsservers name="$($adapter.InterfaceAlias)" source=static address=$($IPv6DNSServers[0]) register=none validate=no | Out-Null
    } else {
        & netsh interface ipv6 set dnsservers name="$($adapter.InterfaceAlias)" source=dhcp | Out-Null
    }

    & ipconfig /flushdns | Out-Null

    return Get-CompactIPConfig -Index $ifIndex -DnsDisplay $DNSServers -IPv6DnsDisplay $IPv6DNSServers
}

function Set-IPProfile {
    <#
    .SYNOPSIS
        Applies a predefined network IP/gateway/DNS configuration profile.
    .DESCRIPTION
        Applies predefined router configuration profiles (OpenWRT, Mine gateway, or DHCP).
    .PARAMETER Name
        Profile name to apply: 'OpenWRT', 'Mine', or 'DHCP'.
    .PARAMETER OpenWRT
        Switch to OpenWRT router profile (Gateway: 10.0.0.1, DNS: 10.0.0.1).
    .PARAMETER Mine
        Switch to personal side-router profile (Gateway: 10.0.0.2, DNS: 10.0.0.2 with IPv6 DNS).
    .PARAMETER Dhcp
        Reset network adapter to automatic IP and DNS (DHCP).
    .PARAMETER Reset
        Alias for -Dhcp.
    .EXAMPLE
        Set-IPProfile -OpenWRT
    .EXAMPLE
        Set-IPProfile OpenWRT
    .EXAMPLE
        Set-IPProfile -Mine
    .EXAMPLE
        Set-IPProfile -Dhcp
    #>
    [CmdletBinding(DefaultParameterSetName = 'Default')]
    [Alias('Set-NetworkProfile')]
    param (
        [Parameter(ParameterSetName = 'Named', Position = 0)]
        [ValidateSet('OpenWRT', 'Mine', 'DHCP', 'Reset', IgnoreCase = $true)]
        [string]$Name,

        [Parameter(ParameterSetName = 'OpenWRT')]
        [switch]$OpenWRT,

        [Parameter(ParameterSetName = 'Mine')]
        [switch]$Mine,

        [Parameter(ParameterSetName = 'Dhcp')]
        [Alias('Reset')]
        [switch]$Dhcp
    )

    $target = if ($PSCmdlet.ParameterSetName -eq 'Named') {
        $Name.ToLowerInvariant()
    } elseif ($OpenWRT) {
        'openwrt'
    } elseif ($Mine) {
        'mine'
    } elseif ($Dhcp) {
        'dhcp'
    } else {
        'openwrt'
    }

    switch ($target) {
        'openwrt' {
            $config = @{
                IPAddress      = '10.0.0.100'
                Gateway        = '10.0.0.1'
                DNSServers     = @('10.0.0.1')
                IPv6DNSServers = @()
            }
            return Set-IPConfig @config
        }
        'mine' {
            $config = @{
                IPAddress      = '10.0.0.100'
                Gateway        = '10.0.0.2'
                DNSServers     = @('10.0.0.2')
                IPv6DNSServers = @('fe80::20c:29ff:fe25:627a')
            }
            return Set-IPConfig @config
        }
        { $_ -in 'dhcp', 'reset' } {
            return Set-IPConfig
        }
        default {
            Write-Error "Unknown IP profile: '$target'. Valid profiles are: OpenWRT, Mine, DHCP."
        }
    }
}

Set-Alias -Name Set-NetworkProfile -Value Set-IPProfile -ErrorAction SilentlyContinue
