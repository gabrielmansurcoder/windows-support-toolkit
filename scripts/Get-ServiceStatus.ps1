<#
.SYNOPSIS
    Mostra o status de servicos do Windows. Somente leitura.

.DESCRIPTION
    Consulta nome, descricao, status atual e tipo de inicializacao
    dos servicos informados. Nao inicia, nao para e nao altera
    nenhum servico.

.EXAMPLE
    .\Get-ServiceStatus.ps1

.EXAMPLE
    .\Get-ServiceStatus.ps1 -Name Spooler, W32Time -OutputFormat Csv
#>
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string[]]$Name = @('Spooler', 'W32Time'),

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

$results = foreach ($serviceName in $Name) {
    try {
        $service = Get-Service -Name $serviceName -ErrorAction Stop
        [pscustomobject]@{
            Nome         = $service.Name
            Descricao    = $service.DisplayName
            Status       = $service.Status
            Inicializacao = $service.StartType
        }
    }
    catch {
        Write-Warning "Servico nao encontrado ou sem acesso: $serviceName"
    }
}

if (-not $results) {
    Write-Warning 'Nenhum servico foi localizado.'
    return
}

Write-Result -Data @($results) -Format $OutputFormat -Path $OutputPath
