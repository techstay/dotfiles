function Get-GenshinGacha {
    <#
    .SYNOPSIS
        Fetches Genshin Impact wish history analysis script.
    .EXAMPLE
        Get-GenshinGacha
    #>
    [CmdletBinding()]
    param()

    Invoke-Expression (Invoke-RestMethod 'https://img.lelaer.com/cn.ps1')
}

function Get-ZZZGacha {
    <#
    .SYNOPSIS
        Fetches Zenless Zone Zero signal search analysis script.
    .EXAMPLE
        Get-ZZZGacha
    #>
    [CmdletBinding()]
    param()

    Invoke-Expression (New-Object Net.WebClient).DownloadString('https://xingqiong-oss.oss-cn-hangzhou.aliyuncs.com/pc/down/zzz_gf.ps1')
}

function Get-StarRailGacha {
    <#
    .SYNOPSIS
        Fetches Honkai: Star Rail warp history analysis script.
    .EXAMPLE
        Get-StarRailGacha
    #>
    [CmdletBinding()]
    param()

    Invoke-Expression (Invoke-RestMethod 'https://img.lelaer.com/srcn.ps1')
}
