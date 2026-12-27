<#
.SYNOPSIS
    Confere se os scripts do toolkit continuam somente leitura.

.DESCRIPTION
    Procura, nos arquivos de ..\scripts, comandos que alteram
    configuracao, servicos, arquivos ou rede. Se encontrar algum,
    lista as ocorrencias e termina com codigo de saida 1.

    Gravar o proprio relatorio de saida (Set-Content) e a unica
    escrita permitida, e ela so acontece quando o usuario informa
    -OutputPath.

.EXAMPLE
    .\Test-ReadOnly.ps1
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptsPath = Join-Path $PSScriptRoot '..\scripts'

$forbiddenPatterns = @(
    'Start-Service',
    'Stop-Service',
    'Restart-Service',
    'Set-Service',
    'Set-NetIPAddress',
    'New-NetIPAddress',
    'Remove-NetIPAddress',
    'Disable-NetAdapter',
    'Enable-NetAdapter',
    'Rename-NetAdapter',
    'Set-ItemProperty',
    'New-ItemProperty',
    'Remove-Item',
    'Clear-Content',
    'netsh',
    'reg add',
    'sc.exe config'
)

$findings = foreach ($pattern in $forbiddenPatterns) {
    Get-ChildItem -LiteralPath $scriptsPath -Filter '*.ps1' |
        Select-String -SimpleMatch -Pattern $pattern
}

if ($findings) {
    Write-Output 'Comandos de alteracao encontrados:'
    $findings | ForEach-Object {
        Write-Output ("{0}:{1} {2}" -f $_.Path, $_.LineNumber, $_.Line.Trim())
    }
    exit 1
}

Write-Output 'OK: nenhum comando de alteracao encontrado nos scripts.'
exit 0
