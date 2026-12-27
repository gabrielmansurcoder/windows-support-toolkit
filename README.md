# Toolkit de suporte para Windows (windows-support-toolkit)

Scripts PowerShell de apoio ao suporte técnico no Windows:
inventário básico da máquina, status de serviços, espaço em disco e
adaptadores de rede com seus endereços IP.

> **Projeto de estudo.** Este repositório foi criado para estudo e
> laboratório. Os exemplos usam apenas valores fictícios.

## Somente leitura

Todos os scripts deste repositório são **somente leitura**:

- nenhum script altera configuração do Windows, da rede ou de
  serviços;
- nenhum script inicia, para ou reinicia serviços;
- nenhum script cria, apaga ou modifica arquivos, com uma única
  exceção: quando você informa `-OutputPath`, o script grava o
  relatório naquele arquivo, e somente nele;
- nenhum script coleta nome de usuário, nome do computador, número
  de série ou endereço MAC.

A conferência disso não depende só desta página: o arquivo
`tests/Test-ReadOnly.ps1` procura comandos de alteração nos scripts
e falha se encontrar algum.

## O problema

Boa parte do atendimento de suporte começa com as mesmas perguntas:
qual é a configuração da máquina, o serviço está rodando, quanto
espaço livre tem o disco, qual é o endereço IP. Responder uma a uma,
abrindo telas diferentes, toma tempo e o resultado fica difícil de
anexar ao chamado. Estes scripts respondem cada pergunta com um
comando e permitem gravar a resposta em texto ou CSV.

## Requisitos

- Windows com PowerShell 5.1 ou PowerShell 7.
- Os scripts de rede usam os cmdlets `Get-NetAdapter` e
  `Get-NetIPAddress`, disponíveis no Windows 8/Server 2012 em
  diante.
- Não é necessário executar como administrador para as consultas
  feitas aqui.

Se a política de execução impedir scripts locais, uma forma comum de
rodar é liberar apenas para a sessão atual:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

## Uso

Inventário básico da máquina:

```powershell
.\scripts\Get-MachineInventory.ps1
```

Status de serviços (sem parâmetros, consulta `Spooler` e `W32Time`):

```powershell
.\scripts\Get-ServiceStatus.ps1 -Name Spooler, W32Time
```

Espaço em disco dos volumes locais:

```powershell
.\scripts\Get-DiskSpace.ps1
```

Adaptadores de rede e endereços IP:

```powershell
.\scripts\Get-NetworkAdapterInfo.ps1
```

Todos aceitam saída em CSV e gravação em arquivo:

```powershell
.\scripts\Get-DiskSpace.ps1 -OutputFormat Csv -OutputPath .\discos.csv
```

No script de rede, o CSV é gerado por seção, porque adaptadores e
endereços têm colunas diferentes:

```powershell
.\scripts\Get-NetworkAdapterInfo.ps1 -Section Addresses -OutputFormat Csv
```

## Cuidados ao compartilhar a saída

A saída do script de rede contém os endereços IP locais da máquina,
e a do inventário contém fabricante e modelo do equipamento. São
informações normais de um chamado de suporte, mas vale revisar o
arquivo antes de enviá-lo para fora da equipe responsável.

## Testes

```powershell
.\tests\Test-ReadOnly.ps1
```

O teste confirma que nenhum comando de alteração entrou nos
scripts. Ele não executa as consultas, então pode ser rodado em
qualquer máquina Windows, sem efeito colateral.

## Limites

- Os scripts mostram o estado no momento da execução. Eles não
  acompanham a máquina ao longo do tempo nem guardam histórico.
- O inventário é básico de propósito: sistema, memória e
  processador. Ele não lista programas instalados nem periféricos.
- Serviço que não existe na máquina gera um aviso e é pulado; os
  demais continuam sendo consultados.
- Os textos de saída dos scripts não usam acentos, para não haver
  problema de codificação no Windows PowerShell 5.1.

## Licença

MIT. Veja o arquivo [LICENSE](LICENSE).
