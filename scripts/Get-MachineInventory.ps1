<#
.SYNOPSIS
    Mostra um inventario basico da maquina. Somente leitura.

.DESCRIPTION
    Consulta sistema operacional, fabricante, modelo, memoria e
    processador. Nao altera nenhuma configuracao e nao coleta nome
    de usuario, nome do computador nem numero de serie.

.EXAMPLE
    .\Get-MachineInventory.ps1

.EXAMPLE
    .\Get-MachineInventory.ps1 -OutputFormat Csv -OutputPath .\inventario.csv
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

$operatingSystem = Get-CimInstance -ClassName Win32_OperatingSystem
$computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem
$processor = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1

$memoryGb = [math]::Round($computerSystem.TotalPhysicalMemory / 1GB, 2)

$inventory = @(
    [pscustomobject]@{ Item = 'Sistema operacional'; Valor = $operatingSystem.Caption }
    [pscustomobject]@{ Item = 'Versao';              Valor = $operatingSystem.Version }
    [pscustomobject]@{ Item = 'Build';               Valor = $operatingSystem.BuildNumber }
    [pscustomobject]@{ Item = 'Ultima inicializacao'; Valor = $operatingSystem.LastBootUpTime }
    [pscustomobject]@{ Item = 'Fabricante';          Valor = $computerSystem.Manufacturer }
    [pscustomobject]@{ Item = 'Modelo';              Valor = $computerSystem.Model }
    [pscustomobject]@{ Item = 'Memoria total (GB)';  Valor = $memoryGb }
    [pscustomobject]@{ Item = 'Processador';         Valor = $processor.Name }
    [pscustomobject]@{ Item = 'Nucleos fisicos';     Valor = $processor.NumberOfCores }
    [pscustomobject]@{ Item = 'Processadores logicos'; Valor = $processor.NumberOfLogicalProcessors }
)

Write-Result -Data $inventory -Format $OutputFormat -Path $OutputPath
