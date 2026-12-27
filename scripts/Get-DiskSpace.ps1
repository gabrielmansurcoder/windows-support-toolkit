<#
.SYNOPSIS
    Mostra o espaco em disco dos volumes locais. Somente leitura.

.DESCRIPTION
    Lista unidade, tamanho total, espaco livre e percentual livre
    dos discos locais fixos. Nao altera arquivos nem configuracoes.

.EXAMPLE
    .\Get-DiskSpace.ps1

.EXAMPLE
    .\Get-DiskSpace.ps1 -OutputFormat Csv -OutputPath .\discos.csv
#>
[CmdletBinding()]
param(
    [ValidateSet('Text', 'Csv')]
    [string]$OutputFormat = 'Text',

    [string]$OutputPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Result {
    param(
        [Parameter(Mandatory = $true)]
        [object[]]$Data,

        [Parameter(Mandatory = $true)]
        [string]$Format,

        [string]$Path
    )

    if ($Format -eq 'Csv') {
        $lines = $Data | ConvertTo-Csv -NoTypeInformation
    }
    else {
        $lines = ($Data | Format-Table -AutoSize | Out-String -Width 300).TrimEnd()
    }

    if ($Path) {
        $lines | Set-Content -LiteralPath $Path -Encoding UTF8
        Write-Output "Resultado gravado em $Path"
    }
    else {
        Write-Output $lines
    }
}

# DriveType 3 = disco local fixo.
$disks = Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3'

$results = foreach ($disk in $disks) {
    if ($disk.Size -and $disk.Size -gt 0) {
        $percentFree = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 1)
    }
    else {
        $percentFree = $null
    }

    [pscustomobject]@{
        Unidade        = $disk.DeviceID
        TamanhoGB      = [math]::Round($disk.Size / 1GB, 2)
        LivreGB        = [math]::Round($disk.FreeSpace / 1GB, 2)
        PercentualLivre = $percentFree
    }
}

if (-not $results) {
    Write-Warning 'Nenhum disco local fixo foi localizado.'
    return
}

Write-Result -Data @($results) -Format $OutputFormat -Path $OutputPath
