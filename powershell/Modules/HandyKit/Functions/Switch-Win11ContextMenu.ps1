function Switch-Win11ContextMenu {
    <#
    .SYNOPSIS
        Toggles between Windows 11 modern context menu and classic context menu.
    .DESCRIPTION
        Modifies HKCU CLSID registry entry {86ca1aa0-34aa-4e8b-a509-50c905bae2a2} and restarts File Explorer.
    .EXAMPLE
        Switch-Win11ContextMenu
    #>
    [CmdletBinding()]
    param()

    $registry = 'HKCU:\SOFTWARE\CLASSES\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}'
    if (Test-Path -Path $registry) {
        Remove-Item -Path $registry -Recurse -Force
        Stop-Process -Name explorer -Force
        Write-Output 'Switched to Windows 11 modern context menu.'
    } else {
        New-Item -Path "$registry\InprocServer32" -Value '' -Force | Out-Null
        Stop-Process -Name explorer -Force
        Write-Output 'Switched to classic context menu.'
    }
}
