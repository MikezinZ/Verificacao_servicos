# Monitor de Serviços do Windows (PowerShell & Python)
Este projeto oferece um par de scripts (um em PowerShell e outro em Python) para monitorar e reiniciar automaticamente serviços essenciais do Windows. Ideal para garantir que aplicações críticas permaneçam ativas, especialmente em máquinas com recursos limitados ou que apresentam falhas na inicialização de serviços.

## O Problema que Este Script Resolve
Algumas máquinas, especialmente as mais antigas ou sobrecarregadas, podem falhar ao iniciar todos os serviços necessários após o boot. Esse cenário é comum em ambientes com sistemas robustos, como PDVs (Pontos de Venda) ou servidores de aplicações leves. Visando evitar problemas com a inicialização de sistemas de monitoramento, backup ou outras aplicações críticas, este script foi desenvolvido para garantir que os serviços essenciais estejam sempre em execução.

## Funcionalidades Principais
* **Monitoramento Contínuo:** Verifica uma lista pré-definida de serviços em intervalos regulares.

* **Reinicialização Automática:** Tenta iniciar qualquer serviço da lista que seja encontrado como "parado".

* **Log Detalhado:** Todas as ações (início da verificação, serviços encontrados, tentativas de reinicialização e resultados) são registradas em um arquivo de log com data e hora.

* **Portátil:** Os scripts são projetados para salvar o arquivo de log na mesma pasta onde são executados, sem necessidade de configurar caminhos fixos.

* **Duas Versões:** Escolha a tecnologia que preferir ou que melhor se adapta ao seu ambiente (PowerShell ou Python).

## Como Usar
***Siga os três passos abaixo: Pré-requisitos, Configuração e Automatização.***

### Pré-requisitos (Apenas para a versão Python)

> Se você optar por usar o script Python (monitor_servicos.py), é necessário ter o Python instalado na máquina e a biblioteca psutil.

1. Instale o Python: Se ainda não tiver, baixe em python.org.

2. Instale a biblioteca psutil: Abra o Prompt de Comando (cmd) ou o PowerShell e execute:

```Bash
pip install psutil
```
### 1. Configuração do Script
Você precisa editar o arquivo de script para listar quais serviços deseja monitorar.

* Para a versão PowerShell (VerificaServicos.ps1):
Abra o arquivo e altere a lista $servicesToCheck.

```PowerShell
# Adicione aqui os nomes de sistema dos serviços a serem monitorados.
$servicesToCheck = @(
    "Spooler",      # Exemplo: Serviço de Impressão
    "wuauserv",     # Exemplo: Serviço do Windows Update
    "BITS"          # Exemplo: Serviço de Transferência Inteligente
)
```
* Para a versão Python (monitor_servicos.py): Abra o arquivo e altere a lista SERVICES_TO_CHECK.

```Python
# Adicione aqui os nomes de sistema dos serviços a serem monitorados.
SERVICES_TO_CHECK = [
    "Spooler",      # Exemplo: Serviço de Impressão
    "wuauserv",     # Exemplo: Serviço do Windows Update
    "BITS"          # Exemplo: Serviço de Transferência Inteligente
]
```
### 2. Automatização com o Agendador de Tarefas
Para que o script rode automaticamente, a melhor forma é usar o ***Agendador de Tarefas*** do Windows.

#### 1. Abra o menu Iniciar e pesquise por "Agendador de Tarefas".

#### 2. No menu à direita, clique em "Criar Tarefa..." (não a "Tarefa Básica").

#### 3. Na aba "Geral":

* Nome: Dê um nome descritivo, como "Monitor de Serviços Essenciais".

* Marque "Executar estando o usuário conectado ou não".

* Marque a caixa "Executar com privilégios mais altos".

* Clique em "Alterar Usuário ou Grupo...", digite SISTEMA, clique em "Verificar nomes" e dê OK.

#### 4. Na aba "Disparadores":

* Clique em "Novo...".

* Em "Iniciar a tarefa", selecione "Na inicialização".

* (Recomendado) Marque "Atrasar tarefa em:" e defina 1 minuto. Isso dá tempo para o sistema operacional se estabilizar antes de rodar o script.

* (Opcional) Para garantir que o serviço continue ativo, marque "Repetir a tarefa a cada:" e defina um intervalo (ex: 30 minutos) com uma duração de "Indefinidamente".

* Garanta que a caixa "Habilitado" esteja marcada e clique em OK.

#### 5.Na aba "Ações":

* Clique em "Novo...".

* Ação: "Iniciar um programa".

Agora, escolha uma das opções abaixo, dependendo do script que você quer usar:

<details>
<summary><strong>Opção A: Configuração para PowerShell (.ps1)</strong></summary>

### Programa/script: powershell.exe

* Adicione argumentos: -ExecutionPolicy Bypass -File "C:\Caminho\Completo\Para\VerificaServicos.ps1"

> Atenção: Substitua "C:\Caminho\Completo\Para\VerificaServicos.ps1" pelo caminho real onde você salvou o arquivo. Uma dica é segurar Shift, clicar com o botão direito no arquivo e escolher "Copiar como caminho".

</details>

<details>
<summary><strong>Opção B: Configuração para Python (.py)</strong></summary>

### Programa/script: pythonw.exe

* Adicione argumentos: "C:\Caminho\Completo\Para\monitor_servicos.py"

> Nota: Usar pythonw.exe (com 'w' no final) é ideal para tarefas de fundo, pois ele executa o script sem abrir uma janela de terminal. Substitua pelo caminho real do seu arquivo .py.

</details>

#### 6. Na aba "Condições":

* Desmarque a opção "Iniciar a tarefa somente se o computador estiver conectado à energia AC". Isso é crucial para que funcione em notebooks fora da tomada.

#### 7. Clique em OK para salvar a tarefa.

### Pronto! O script agora será executado automaticamente conforme programado, garantindo que seus serviços importantes estejam sempre ativos.
<hr>

> Criado por Miguel Melo