function Get-DotnetVersion {
    <#
    .SYNOPSIS
        Detects installed .NET Framework and modern .NET runtimes.
    .DESCRIPTION
        Inspects registry setup keys for .NET Framework and checks the dotnet CLI for modern .NET runtimes.
    .EXAMPLE
        Get-DotnetVersion
    #>
    [CmdletBinding()]
    param()

    $registrySuffixes = @('v2.0.50727', 'v3.0', 'v3.5', 'v4\Full')
    $dotnetFrameworkRegistryBase = 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP'

    foreach ($suffix in $registrySuffixes) {
        $regPath = Join-Path -Path $dotnetFrameworkRegistryBase -ChildPath $suffix
        $version = Get-ItemPropertyValue -Path $regPath -Name 'Version' -ErrorAction SilentlyContinue
        if ($version) {
            [PSCustomObject]@{
                Product = '.NET Framework'
                Version = $version
            }
        }
    }

    if (Get-Command -Name 'dotnet' -ErrorAction SilentlyContinue) {
        $dotnetCliVersion = & dotnet --version
        $product = if ($dotnetCliVersion -match '^[123]\.') { '.NET Core' } else { '.NET' }
        [PSCustomObject]@{
            Product = $product
            Version = $dotnetCliVersion
        }
    }
}
