<#
.SYNOPSIS
    Mostra adaptadores de rede e enderecos IP. Somente leitura.

.DESCRIPTION
    Lista os adaptadores (nome, descricao, status e velocidade) e
    os enderecos IP configurados. Nao altera nenhuma configuracao
    de rede e nao coleta o endereco MAC.

    A saida contem os enderecos IP locais da maquina. Revise o
    resultado antes de compartilhar com outras pessoas.

.EXAMPLE
    .\Get-NetworkAdapterInfo.ps1

.EXAMPLE
    .\Get-NetworkAdapterInfo.ps1 -Section Addresses -OutputFormat Csv
#>
[CmdletBinding()]
param(
    [ValidateSet('Adapters', 'Addresses', 'Both')]
    [string]$Section = 'Both',

    [ValidateSet('Text', 'Csv')]
    [string]$OutputFormat = 'Text',

    [string]$OutputPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($Section -eq 'Both' -and ($OutputFormat -eq 'Csv' -or $OutputPath)) {
    throw 'Para gerar CSV ou gravar em arquivo, informe -Section Adapters ou -Section Addresses.'
}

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

if ($Section -in @('Adapters', 'Both')) {
    $adapters = Get-NetAdapter | Sort-Object -Property Name | ForEach-Object {
        [pscustomobject]@{
            Nome       = $_.Name
            Descricao  = $_.InterfaceDescription
            Status     = $_.Status
            Velocidade = $_.LinkSpeed
        }
    }

    if ($Section -eq 'Both') {
        Write-Output 'Adaptadores de rede'
    }
    Write-Result -Data @($adapters) -Format $OutputFormat -Path $OutputPath
}

if ($Section -in @('Addresses', 'Both')) {
    $addresses = Get-NetIPAddress |
        Sort-Object -Property InterfaceAlias, AddressFamily |
        ForEach-Object {
            [pscustomobject]@{
                Interface  = $_.InterfaceAlias
                Familia    = $_.AddressFamily
                EnderecoIP = $_.IPAddress
                Prefixo    = $_.PrefixLength
            }
        }

    if ($Section -eq 'Both') {
        Write-Output ''
        Write-Output 'Enderecos IP'
        Write-Result -Data @($addresses) -Format $OutputFormat
    }
    else {
        Write-Result -Data @($addresses) -Format $OutputFormat -Path $OutputPath
    }
}
