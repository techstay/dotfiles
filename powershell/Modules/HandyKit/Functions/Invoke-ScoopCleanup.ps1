function Invoke-ScoopCleanup {
    <#
    .SYNOPSIS
        Cleans up old Scoop app versions and purges package cache.
    .DESCRIPTION
        Invokes 'scoop cleanup *' and 'scoop cache rm *' if Scoop is installed.
    .EXAMPLE
        Invoke-ScoopCleanup
    #>
    [CmdletBinding()]
    param()

    if (Get-Command -Name 'scoop' -ErrorAction SilentlyContinue) {
        scoop cleanup *
        scoop cache rm *
    } else {
        Write-Warning 'Scoop command was not found in PATH.'
    }
}
