# =================================================================
# 		- VerificaServicos.ps1 -
#  Monitora uma lista de serviços do Windows. Se um
#  serviço estiver parado, tenta iniciá-lo e registra
#  todas as ações em um arquivo de log.
# =================================================================

# --- Configuração ---
# Adicione aqui os nomes de sistema dos serviços a serem monitorados.
# Estes são apenas exemplos. Adapte os serviços abaixo a partir de sua necessidade!!
$servicesToCheck = @(
    "Spooler",      # Serviço de Impressão do Windows
    "wuauserv",     # Serviço do Windows Update
    "BITS"          # Serviço de Transferência Inteligente em Segundo Plano
)


# Caminho do arquivo de log. 
# Salvando o arquivo de logs no mesmo repositório do .ps1
$logFile = Join-Path $PSScriptRoot "log_servicos.txt"

# --- Lógica Principal ---
# Data e hora atual para o log
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Garante que o arquivo de log exista e inicia o log da sessão
if (-not (Test-Path $logFile)) {
    New-Item -Path $PSScriptRoot -Name "log_servicos.txt" -ItemType File | Out-Null
}
Add-Content -Path $logFile -Value "[$timestamp] Iniciando verificação dos serviços..."

# Loop para verificar cada serviço da lista
foreach ($serviceName in $servicesToCheck) {
    try {
        # Pega o objeto do serviço pelo nome
        $service = Get-Service -Name $serviceName -ErrorAction Stop

        # Verifica se o status do serviço é diferente de 'Running' (Rodando)
        if ($service.Status -ne 'Running') {
            # Loga a tentativa de início
            $logMessage = "[$timestamp] Alerta: Serviço '$($service.DisplayName)' ($serviceName) encontrado como '$($service.Status)'. Tentando iniciar..."
            Write-Host $logMessage -ForegroundColor Yellow
            Add-Content -Path $logFile -Value $logMessage

            # Tenta iniciar o serviço
            Start-Service -Name $serviceName

            # Pausa por 5 segundos para dar tempo do serviço subir
            Start-Sleep -Seconds 5

            # Verifica novamente o status após a tentativa de início
            $service = Get-Service -Name $serviceName # Atualiza o status
            if ($service.Status -eq 'Running') {
                $successMessage = "[$timestamp] Sucesso: Serviço '$($service.DisplayName)' ($serviceName) iniciado com êxito."
                Write-Host $successMessage -ForegroundColor Green
                Add-Content -Path $logFile -Value $successMessage
            } else {
                $failureMessage = "[$timestamp] Falha: Não foi possível iniciar o serviço '$($service.DisplayName)' ($serviceName). Status atual: '$($service.Status)'."
                Write-Host $failureMessage -ForegroundColor Red
                Add-Content -Path $logFile -Value $failureMessage
            }
        } else {
            # Se o serviço já estiver rodando, só registra no console (opcional)
            Write-Host "[$timestamp] Info: Serviço '$($service.DisplayName)' ($serviceName) já está em execução." -ForegroundColor Cyan
        }
    } catch {
        # Captura erros, como um serviço que não existe na máquina
        $errorMessage = "[$timestamp] Erro Crítico: O serviço '$serviceName' não foi encontrado ou ocorreu um erro ao acessá-lo. Detalhes: $($_.Exception.Message)"
        Write-Host $errorMessage -ForegroundColor Red
        Add-Content -Path $logFile -Value $errorMessage
    }
}

Add-Content -Path $logFile -Value "[$timestamp] Verificação concluída."
Add-Content -Path $logFile -Value "-----------------------------------------------------"

# Miguel Melo
# github: https://github.com/MikezinZ
# linkedin: https://www.linkedin.com/in/miguelhmelo/