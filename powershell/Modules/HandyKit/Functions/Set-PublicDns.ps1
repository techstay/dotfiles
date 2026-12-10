function Set-PublicDns {
    <#
    .SYNOPSIS
        Configures public DNS server addresses on active physical network adapters.
    .DESCRIPTION
        Sets DNS servers to Aliyun, DNSPod, 114DNS, or resets to default DHCP.
    .PARAMETER Default
        Resets DNS configuration to automatic (DHCP).
    .PARAMETER Aliyun
        Sets DNS to Aliyun DNS (223.5.5.5, 223.6.6.6).
    .PARAMETER DnsPod
        Sets DNS to DNSPod / Tencent Public DNS (119.29.29.29, 119.28.28.28).
    .PARAMETER OneOneFour
        Sets DNS to 114DNS (114.114.114.114, 114.114.115.115).
    .EXAMPLE
        Set-PublicDns -Aliyun
    #>
    [CmdletBinding(DefaultParameterSetName = 'Default')]
    param(
        [Parameter(ParameterSetName = 'Default')]
        [switch]$Default,

        [Parameter(ParameterSetName = 'Aliyun')]
        [switch]$Aliyun,

        [Parameter(ParameterSetName = 'DnsPod')]
        [switch]$DnsPod,

        [Parameter(ParameterSetName = 'OneOneFour')]
        [switch]$OneOneFour
    )

    $interfaceIndexes = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | Select-Object -ExpandProperty ifIndex
    if (-not $interfaceIndexes) {
        $interfaceIndexes = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Select-Object -ExpandProperty ifIndex
    }

    foreach ($index in $interfaceIndexes) {
        if ($Default) {
            Set-DnsClientServerAddress -InterfaceIndex $index -ResetServerAddresses
        } elseif ($Aliyun) {
            Set-DnsClientServerAddress -InterfaceIndex $index -ServerAddresses @('223.5.5.5', '223.6.6.6')
        } elseif ($DnsPod) {
            Set-DnsClientServerAddress -InterfaceIndex $index -ServerAddresses @('119.29.29.29', '119.28.28.28')
        } elseif ($OneOneFour) {
            Set-DnsClientServerAddress -InterfaceIndex $index -ServerAddresses @('114.114.114.114', '114.114.115.115')
        }
    }
}
