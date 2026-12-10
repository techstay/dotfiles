function Set-GradleEnvironment {
    <#
    .SYNOPSIS
        Sets the user GRADLE_OPTS environment variable with UTF-8 encoding.
    .DESCRIPTION
        Configures GRADLE_OPTS to '-Dfile.encoding=utf-8' at the user environment level.
    .EXAMPLE
        Set-GradleEnvironment
    #>
    [CmdletBinding()]
    param()

    [Environment]::SetEnvironmentVariable('GRADLE_OPTS', '-Dfile.encoding=utf-8', 'User')
    Write-Verbose "Configured user GRADLE_OPTS='-Dfile.encoding=utf-8'"
}
