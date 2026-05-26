#!/bin/bash

# ==========================================================
# Script: deploy_services.sh
# Descripción:
# Automatiza el despliegue de los servicios de la infraestructura TI.
# Servicios desplegados: Nginx, MySQL, SSH, NTP y Samba.
# Proyecto: Administración de Infraestructura TI - HACEB
# ==========================================================

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/deploy.log"

mkdir -p "$LOG_DIR"

echo "==================================================" | tee -a "$LOG_FILE"
echo "INICIO DEL DESPLIEGUE DE SERVICIOS" | tee -a "$LOG_FILE"
echo "Fecha: $(date)" | tee -a "$LOG_FILE"
echo "Directorio del proyecto: $PROJECT_DIR" | tee -a "$LOG_FILE"
echo "==================================================" | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "[1/6] Verificando si Docker está instalado..." | tee -a "$LOG_FILE"

if ! command -v docker >/dev/null 2>&1; then
    echo "ERROR: Docker no está instalado en el sistema." | tee -a "$LOG_FILE"
    exit 1
else
    echo "Docker está instalado correctamente." | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[2/6] Verificando si Docker Compose está disponible..." | tee -a "$LOG_FILE"

if ! docker compose version >/dev/null 2>&1; then
    echo "ERROR: Docker Compose no está disponible." | tee -a "$LOG_FILE"
    exit 1
else
    echo "Docker Compose está disponible correctamente." | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[3/6] Verificando estado del servicio Docker..." | tee -a "$LOG_FILE"

if ! systemctl is-active --quiet docker; then
    echo "Docker no está activo. Iniciando servicio Docker..." | tee -a "$LOG_FILE"
    sudo systemctl start docker

    if systemctl is-active --quiet docker; then
        echo "Docker fue iniciado correctamente." | tee -a "$LOG_FILE"
    else
        echo "ERROR: No fue posible iniciar Docker." | tee -a "$LOG_FILE"
        exit 1
    fi
else
    echo "Docker ya se encuentra activo." | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[4/6] Validando archivo docker-compose.yml..." | tee -a "$LOG_FILE"

if [ ! -f "$PROJECT_DIR/docker-compose.yml" ]; then
    echo "ERROR: No se encontró docker-compose.yml en $PROJECT_DIR" | tee -a "$LOG_FILE"
    exit 1
else
    echo "Archivo docker-compose.yml encontrado correctamente." | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[5/6] Desplegando servicios con Docker Compose..." | tee -a "$LOG_FILE"

cd "$PROJECT_DIR" || exit 1

sudo docker compose up -d | tee -a "$LOG_FILE"

if [ ${PIPESTATUS[0]} -eq 0 ]; then
    echo "Servicios desplegados correctamente." | tee -a "$LOG_FILE"
else
    echo "ERROR: Falló el despliegue de servicios." | tee -a "$LOG_FILE"
    exit 1
fi

echo "" | tee -a "$LOG_FILE"
echo "[6/6] Verificando contenedores activos..." | tee -a "$LOG_FILE"

sudo docker ps | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "==================================================" | tee -a "$LOG_FILE"
echo "DESPLIEGUE FINALIZADO" | tee -a "$LOG_FILE"
echo "Fecha: $(date)" | tee -a "$LOG_FILE"
echo "Log generado en: $LOG_FILE" | tee -a "$LOG_FILE"
echo "==================================================" | tee -a "$LOG_FILE"
