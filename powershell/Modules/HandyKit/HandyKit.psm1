# ------------------------------------------------------------------------------
# HandyKit - Root Module Loader
# ------------------------------------------------------------------------------

$functionFiles = Get-ChildItem -Path (Join-Path -Path $PSScriptRoot -ChildPath 'Functions') -Filter '*.ps1' -File
foreach ($file in $functionFiles) {
    . $file.FullName
}

# Export functions and module aliases
Export-ModuleMember -Function * -Alias *
