# =====================================================================
# 			- monitor_servicos.py -
# 	     Monitora uma lista de serviços do Windows. Se um
#            serviço estiver parado, tenta iniciá-lo e registra
#            todas as ações em um arquivo de log.
#
# REQUISITOS: Antes de rodar o arquivo. Abra o cmd ou powershell 
#             como administrador e rode o comando: 
#			pip install psutil
# =====================================================================

import psutil
import time
import logging
from pathlib import Path

# --- Configuração ---
# Adicione aqui o nome dos seviços que serão monitorados.
# Os serviços abaixo são exemplos. altere os serviços abaixo 
# de acordo com a sua necessidade
SERVICES_TO_CHECK = [
    "Spooler",      # Serviço de Impressão do Windows
    "wuauserv",     # Serviço do Windows Update
    "BITS"          # Serviço de Transferência Inteligente em Segundo Plano
]

# Caminho do arquivo de log.
# O log será salvo na mesma pasta onde o script Python está localizado.
SCRIPT_DIR = Path(__file__).parent
LOG_FILE = SCRIPT_DIR / "log_servicos_python.txt"

# --- Configuração do Logger ---
# Cria um logger profissional que salva em arquivo e mostra no console.
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    datefmt='%Y-%m-%d %H:%M:%S',
    handlers=[
        logging.FileHandler(LOG_FILE),
        logging.StreamHandler()
    ]
)

# --- Lógica Principal ---
logging.info("Iniciando verificação dos serviços...")

for service_name in SERVICES_TO_CHECK:
    try:
        # Pega o objeto do serviço pelo nome
        service = psutil.win_service_get(service_name)
        
        # Verifica se o status é diferente de 'running'
        if service.status() != 'running':
            logging.warning(f"Alerta: Serviço '{service.display_name()}' ({service_name}) encontrado como '{service.status()}'. Tentando iniciar...")
            
            # Tenta iniciar o serviço
            service.start()
            
            # Pausa por 5 segundos para dar tempo do serviço subir
            time.sleep(5)
            
            # Verifica novamente o status após a tentativa de início
            if service.status() == 'running':
                logging.info(f"Sucesso: Serviço '{service.display_name()}' ({service_name}) iniciado com êxito.")
            else:
                logging.error(f"Falha: Não foi possível iniciar o serviço '{service.display_name()}' ({service_name}). Status atual: '{service.status()}'.")
        else:
            # Se já estiver rodando, só loga como informação
            logging.info(f"Info: Serviço '{service.display_name()}' ({service_name}) já está em execução.")
            
    except psutil.NoSuchProcess:
        # Captura o erro específico se o serviço não for encontrado
        logging.error(f"Erro Crítico: O serviço '{service_name}' não foi encontrado nesta máquina.")
    except Exception as e:
        # Captura qualquer outro erro que possa ocorrer
        logging.error(f"Erro Crítico ao acessar o serviço '{service_name}'. Detalhes: {e}")

logging.info("Verificação concluída.")
logging.info("-----------------------------------------------------")


# Miguel Melo
# github: https://github.com/MikezinZ
# linkedin: https://www.linkedin.com/in/miguelhmelo/