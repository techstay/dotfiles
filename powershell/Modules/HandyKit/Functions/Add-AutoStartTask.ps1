function Add-AutoStartTask {
    <#
    .SYNOPSIS
        Registers a Windows Scheduled Task that automatically starts at user logon.
    .DESCRIPTION
        Creates or updates a Scheduled Task to run a script in background via pwsh.exe at logon.
    .PARAMETER TaskName
        The identifier for the scheduled task.
    .PARAMETER ScriptPath
        The full path to the PowerShell script or executable to launch.
    .PARAMETER TaskDescription
        Optional description for the scheduled task.
    .PARAMETER DelayMinutes
        Optional random delay in minutes before executing after logon. Defaults to 0.
    .PARAMETER TaskPath
        Task Scheduler folder path. Defaults to '\mine'.
    .EXAMPLE
        Add-AutoStartTask -TaskName 'DailySync' -ScriptPath 'C:\scripts\sync.ps1' -DelayMinutes 1
    #>
    [CmdletBinding()]
    [Alias('Register-AutoStartTask')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$TaskName,

        [Parameter(Mandatory = $true, Position = 1)]
        [string]$ScriptPath,

        [Parameter(Position = 2)]
        [string]$TaskDescription = 'User auto-start background task',

        [Parameter(Position = 3)]
        [int]$DelayMinutes = 0,

        [Parameter(Position = 4)]
        [string]$TaskPath = '\mine'
    )

    $existingTask = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($existingTask) {
        Write-Verbose "Removing existing task: $TaskName"
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    }

    $pwshExe = (Get-Command 'pwsh.exe' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1)
    if (-not $pwshExe) {
        $pwshExe = 'powershell.exe'
    }

    $action = New-ScheduledTaskAction -Execute $pwshExe -Argument "-ExecutionPolicy Bypass -NoProfile -WindowStyle Hidden -File `"$ScriptPath`""
    $trigger = New-ScheduledTaskTrigger -AtLogOn
    if ($DelayMinutes -gt 0) {
        $trigger.RandomDelay = (New-TimeSpan -Minutes $DelayMinutes)
    }

    $settings = New-ScheduledTaskSettingsSet `
        -AllowStartIfOnBatteries `
        -DontStopIfGoingOnBatteries `
        -StartWhenAvailable `
        -ExecutionTimeLimit (New-TimeSpan -Hours 0) `
        -RestartCount 3 `
        -RestartInterval (New-TimeSpan -Minutes 1) `
        -Compatibility Win8

    $principal = New-ScheduledTaskPrincipal -RunLevel Highest -UserId $env:USERNAME

    Register-ScheduledTask -TaskName $TaskName `
        -TaskPath $TaskPath `
        -Description $TaskDescription `
        -Action $action `
        -Trigger $trigger `
        -Settings $settings `
        -Principal $principal `
        -Force | Out-Null

    Write-Output "Scheduled task '$TaskName' registered successfully in '$TaskPath'."
}

Set-Alias -Name Register-AutoStartTask -Value Add-AutoStartTask -ErrorAction SilentlyContinue
