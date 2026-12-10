function Remove-ToRecycleBin {
    <#
    .SYNOPSIS
        Safely removes files or directories by sending them to the Windows Recycle Bin.
    .DESCRIPTION
        Uses Microsoft.VisualBasic.FileIO.FileSystem to move items to the Recycle Bin instead of permanent deletion.
    .PARAMETER LiteralPath
        Specifies paths to items to delete.
    .PARAMETER Force
        Forces deletion of read-only files.
    .EXAMPLE
        trash ./temp.txt
        Remove-ToRecycleBin -LiteralPath ./cache -Force
    #>
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName, Position = 0)]
        [Alias('FullName', 'Path')]
        [string[]]$LiteralPath,

        [switch]$Force
    )

    begin {
        Add-Type -AssemblyName Microsoft.VisualBasic -ErrorAction SilentlyContinue
    }

    process {
        foreach ($p in $LiteralPath) {
            # Wildcard and special character compatibility
            if ($p -match '[\*\?]') {
                $resolvedItems = Get-Item -Path $p -ErrorAction SilentlyContinue
            } else {
                $resolvedItems = Get-Item -LiteralPath $p -ErrorAction SilentlyContinue
            }

            if (-not $resolvedItems) {
                Write-Warning "Path not found: $p"
                continue
            }

            foreach ($resolved in $resolvedItems) {
                if ($PSCmdlet.ShouldProcess($resolved.FullName, 'Send to Recycle Bin')) {
                    try {
                        if ($resolved.PSIsContainer) {
                            $cancel = if ($Force) { [Microsoft.VisualBasic.FileIO.UICancelOption]::ThrowException } else { [Microsoft.VisualBasic.FileIO.UICancelOption]::DoNothing }
                            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($resolved.FullName, [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs, [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin, $cancel)
                        } else {
                            if (-not $Force -and ($resolved.Attributes -band [System.IO.FileAttributes]::ReadOnly)) {
                                Write-Warning "Read-only file: $($resolved.FullName). Use -Force to override."
                                continue
                            }
                            if ($Force -and ($resolved.Attributes -band [System.IO.FileAttributes]::ReadOnly)) {
                                $resolved.Attributes = $resolved.Attributes -bxor [System.IO.FileAttributes]::ReadOnly
                            }
                            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($resolved.FullName, [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs, [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin)
                        }
                        Write-Verbose "Sent to Recycle Bin: $($resolved.FullName)"
                    } catch {
                        Write-Warning "Failed: $($resolved.FullName) - $_"
                    }
                }
            }
        }
    }
}
