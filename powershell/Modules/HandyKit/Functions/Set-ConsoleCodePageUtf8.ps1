function Set-ConsoleCodePageUtf8 {
    <#
    .SYNOPSIS
        Sets the default Windows console code page to UTF-8 (65001).
    .DESCRIPTION
        Configures the Command Processor AutoRun registry key to execute chcp 65001.
    .EXAMPLE
        Set-ConsoleCodePageUtf8
    #>
    [CmdletBinding()]
    param()

    $registryKey = 'HKLM:\Software\Microsoft\Command Processor'
    if (Get-ItemProperty -Path $registryKey -Name 'Autorun' -ErrorAction SilentlyContinue) {
        Set-ItemProperty -Path $registryKey -Name 'Autorun' -Value '@chcp 65001>nul' -Type String
    } else {
        New-ItemProperty -Path $registryKey -Name 'Autorun' -Value '@chcp 65001>nul' -PropertyType String | Out-Null
    }
}
