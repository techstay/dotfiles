function Get-ProgramsWithPorts {
    <#
    .SYNOPSIS
        Lists active listening TCP ports and their associated processes.
    .DESCRIPTION
        Queries NetTCPConnection for sockets in 'Listen' state and resolves the corresponding process names.
    .PARAMETER Ports
        Optional list of port numbers to filter by. If omitted, all listening TCP ports are returned.
    .EXAMPLE
        Get-ProgramsWithPorts
    .EXAMPLE
        Get-ProgramsWithPorts -Ports 8080, 7890
    .EXAMPLE
        Get-ListeningPort 9222
    #>
    [CmdletBinding()]
    [Alias('Get-ListeningPort')]
    param (
        [Parameter(Position = 0, ValueFromPipeline)]
        [int[]]$Ports = @()
    )

    $connections = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue
    if ($Ports.Count -gt 0) {
        $connections = $connections | Where-Object { $Ports -contains $_.LocalPort }
    }

    $processMap = @{}
    $procIds = $connections | Select-Object -ExpandProperty OwningProcess -Unique
    foreach ($pidNum in $procIds) {
        if ($pidNum -and $pidNum -gt 0) {
            $p = Get-Process -Id $pidNum -ErrorAction SilentlyContinue
            if ($p) {
                $processMap[$pidNum] = $p.ProcessName
            }
        }
    }

    $connections | ForEach-Object {
        $pName = if ($processMap.ContainsKey($_.OwningProcess)) { $processMap[$_.OwningProcess] } else { 'Unknown' }
        [PSCustomObject]@{
            Port         = $_.LocalPort
            ProcessName  = $pName
            PID          = $_.OwningProcess
            LocalAddress = $_.LocalAddress
            CreationTime = $_.CreationTime
        }
    } | Sort-Object -Property Port
}

Set-Alias -Name Get-ListeningPort -Value Get-ProgramsWithPorts -ErrorAction SilentlyContinue
