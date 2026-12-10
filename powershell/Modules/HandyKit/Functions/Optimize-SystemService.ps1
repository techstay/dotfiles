function Optimize-SystemService {
    <#
    .SYNOPSIS
        Stops unwanted background software services and disables automatic startup.
    .DESCRIPTION
        Identifies third-party background services, stops them, and switches startup type to Manual.
    .PARAMETER ServiceNames
        Array of service names to optimize.
    .EXAMPLE
        Optimize-SystemService
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [string[]]$ServiceNames = @(
            'QiyiService',
            'PPTVService',
            'XLNXService'
        )
    )

    Get-Service | Where-Object { $_.Name -in $ServiceNames } | ForEach-Object {
        if ($PSCmdlet.ShouldProcess($_.Name, 'Stop service and set startup type to Manual')) {
            Stop-Service -InputObject $_ -Force -ErrorAction SilentlyContinue
            Set-Service -InputObject $_ -StartupType Manual -ErrorAction SilentlyContinue
            Write-Verbose "Optimized service: $($_.Name) (Stopped and set to Manual)"
        }
    }
}
