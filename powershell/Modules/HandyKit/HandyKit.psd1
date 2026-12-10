@{
    RootModule = 'HandyKit.psm1'
    ModuleVersion = '1.1.0'
    GUID = '050b12d0-b89e-431f-b169-72f83c218586'
    Author = 'techstay'
    CompanyName = 'techstay'
    Copyright = '(c) techstay. All rights reserved.'
    Description = 'Handy utility toolkit and productivity cmdlets for Windows daily workflows.'
    PowerShellVersion = '5.1'

    FunctionsToExport = @(
        'Add-AutoStartTask',
        'Get-DotnetVersion',
        'Get-GameGacha',
        'Get-GenshinGacha',
        'Get-ListeningPort',
        'Get-ProgramsWithPorts',
        'Get-StarRailGacha',
        'Get-ZZZGacha',
        'Invoke-ScoopCleanup',
        'Optimize-SystemService',
        'Register-AutoStartTask',
        'Remove-ToRecycleBin',
        'Set-ConsoleCodePageUtf8',
        'Set-GradleEnvironment',
        'Set-IPConfig',
        'Set-IPProfile',
        'Set-NetworkProfile',
        'Set-NtpServer',
        'Set-PublicDns',
        'Switch-Win11ContextMenu'
    )

    CmdletsToExport = @()
    VariablesToExport = '*'
    AliasesToExport = @(
        'Get-ListeningPort',
        'Register-AutoStartTask',
        'Set-NetworkProfile'
    )

    PrivateData = @{
        PSData = @{
            Tags = @('Utility', 'Dotfiles', 'Productivity', 'Toolbox', 'Windows', 'Network')
            ProjectUri = 'https://github.com/techstay/dotfiles'
        }
    }
}
