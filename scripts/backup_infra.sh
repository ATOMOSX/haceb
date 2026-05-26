#!/bin/bash

# ==========================================================
# Script: backup_infra.sh
# Descripción:
# Automatiza el respaldo de la infraestructura TI.
# Respalda MySQL, archivos Samba, sitio web Nginx y docker-compose.yml.
# Proyecto: Administración de Infraestructura TI - HACEB
# ==========================================================

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BACKUP_DIR="$PROJECT_DIR/backup"
LOG_DIR="$PROJECT_DIR/logs"

DATE=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_NAME="backup_haceb_$DATE"
BACKUP_PATH="$BACKUP_DIR/$BACKUP_NAME"
LOG_FILE="$LOG_DIR/backup.log"

MYSQL_CONTAINER="mysql_server"
MYSQL_USER="root"
MYSQL_PASSWORD="2026"
MYSQL_DATABASE="proyecto"

SAMBA_DATA="/docker-data/samba"
WEB_DATA="$PROJECT_DIR/web"
COMPOSE_FILE="$PROJECT_DIR/docker-compose.yml"

mkdir -p "$BACKUP_PATH"
mkdir -p "$LOG_DIR"

echo "==================================================" | tee -a "$LOG_FILE"
echo "INICIO DEL BACKUP DE INFRAESTRUCTURA" | tee -a "$LOG_FILE"
echo "Fecha: $(date)" | tee -a "$LOG_FILE"
echo "Directorio del proyecto: $PROJECT_DIR" | tee -a "$LOG_FILE"
echo "Destino temporal del backup: $BACKUP_PATH" | tee -a "$LOG_FILE"
echo "==================================================" | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "[1/6] Verificando contenedor MySQL..." | tee -a "$LOG_FILE"

if sudo docker ps --format '{{.Names}}' | grep -q "^${MYSQL_CONTAINER}$"; then
    echo "Contenedor MySQL activo: $MYSQL_CONTAINER" | tee -a "$LOG_FILE"
    echo "Realizando backup de base de datos MySQL..." | tee -a "$LOG_FILE"

    sudo docker exec "$MYSQL_CONTAINER" mysqldump -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE" > "$BACKUP_PATH/mysql_backup.sql"

    if [ $? -eq 0 ]; then
        echo "Backup de MySQL generado correctamente." | tee -a "$LOG_FILE"
    else
        echo "ERROR: Falló el backup de MySQL." | tee -a "$LOG_FILE"
        echo "Verifica usuario, contraseña y nombre de base de datos." | tee -a "$LOG_FILE"
    fi
else
    echo "ADVERTENCIA: El contenedor $MYSQL_CONTAINER no está activo o no existe." | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[2/6] Respaldando archivos compartidos de Samba..." | tee -a "$LOG_FILE"

if [ -d "$SAMBA_DATA" ]; then
    sudo cp -r "$SAMBA_DATA" "$BACKUP_PATH/samba_data"

    if [ $? -eq 0 ]; then
        echo "Backup de Samba realizado correctamente." | tee -a "$LOG_FILE"
    else
        echo "ERROR: No se pudo respaldar Samba." | tee -a "$LOG_FILE"
    fi
else
    echo "ADVERTENCIA: No existe el directorio $SAMBA_DATA" | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[3/6] Respaldando archivos del sitio web..." | tee -a "$LOG_FILE"

if [ -d "$WEB_DATA" ]; then
    cp -r "$WEB_DATA" "$BACKUP_PATH/web_data"

    if [ $? -eq 0 ]; then
        echo "Backup del sitio web realizado correctamente." | tee -a "$LOG_FILE"
    else
        echo "ERROR: No se pudo respaldar el sitio web." | tee -a "$LOG_FILE"
    fi
else
    echo "ADVERTENCIA: No existe el directorio $WEB_DATA" | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[4/6] Respaldando archivo docker-compose.yml..." | tee -a "$LOG_FILE"

if [ -f "$COMPOSE_FILE" ]; then
    cp "$COMPOSE_FILE" "$BACKUP_PATH/docker-compose.yml"

    if [ $? -eq 0 ]; then
        echo "docker-compose.yml respaldado correctamente." | tee -a "$LOG_FILE"
    else
        echo "ERROR: No se pudo respaldar docker-compose.yml." | tee -a "$LOG_FILE"
    fi
else
    echo "ADVERTENCIA: No se encontró docker-compose.yml." | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[5/6] Comprimiendo backup..." | tee -a "$LOG_FILE"

cd "$BACKUP_DIR" || exit 1

tar -czf "$BACKUP_NAME.tar.gz" "$BACKUP_NAME"

if [ $? -eq 0 ]; then
    rm -rf "$BACKUP_NAME"
    echo "Backup comprimido correctamente." | tee -a "$LOG_FILE"
    echo "Archivo generado: $BACKUP_DIR/$BACKUP_NAME.tar.gz" | tee -a "$LOG_FILE"
else
    echo "ERROR: Falló la compresión del backup." | tee -a "$LOG_FILE"
    exit 1
fi

echo "" | tee -a "$LOG_FILE"
echo "[6/6] Verificando archivo final..." | tee -a "$LOG_FILE"

ls -lh "$BACKUP_DIR/$BACKUP_NAME.tar.gz" | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "==================================================" | tee -a "$LOG_FILE"
echo "BACKUP FINALIZADO" | tee -a "$LOG_FILE"
echo "Fecha: $(date)" | tee -a "$LOG_FILE"
echo "Log generado en: $LOG_FILE" | tee -a "$LOG_FILE"
echo "==================================================" | tee -a "$LOG_FILE"
