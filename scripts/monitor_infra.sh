#!/bin/bash

# ==========================================================
# Script: monitor_infra.sh
# Descripción:
# Automatiza el monitoreo básico de la infraestructura TI.
# Revisa contenedores, recursos del sistema, RAID, LVM, puertos y logs.
# Proyecto: Administración de Infraestructura TI - HACEB
# ==========================================================

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_DIR="$PROJECT_DIR/logs"

DATE=$(date +"%Y-%m-%d_%H-%M-%S")
REPORT_FILE="$LOG_DIR/monitor_report_$DATE.log"

CONTAINERS=("nginx_server" "mysql_server" "ssh_server" "ntp_server" "samba_server")

mkdir -p "$LOG_DIR"

echo "==================================================" | tee "$REPORT_FILE"
echo "REPORTE DE MONITOREO DE INFRAESTRUCTURA TI" | tee -a "$REPORT_FILE"
echo "Fecha: $(date)" | tee -a "$REPORT_FILE"
echo "Servidor: $(hostname)" | tee -a "$REPORT_FILE"
echo "Directorio del proyecto: $PROJECT_DIR" | tee -a "$REPORT_FILE"
echo "==================================================" | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "[1/9] Estado general de Docker" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"

if systemctl is-active --quiet docker; then
    echo "Docker está activo." | tee -a "$REPORT_FILE"
else
    echo "ADVERTENCIA: Docker no está activo." | tee -a "$REPORT_FILE"
fi

echo "" | tee -a "$REPORT_FILE"
echo "[2/9] Contenedores Docker" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"
sudo docker ps -a | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "[3/9] Validación individual de servicios" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"

for container in "${CONTAINERS[@]}"
do
    if sudo docker ps --format '{{.Names}}' | grep -q "^${container}$"; then
        echo "OK: $container está en ejecución." | tee -a "$REPORT_FILE"
    elif sudo docker ps -a --format '{{.Names}}' | grep -q "^${container}$"; then
        echo "ADVERTENCIA: $container existe, pero no está en ejecución." | tee -a "$REPORT_FILE"
    else
        echo "ERROR: $container no existe." | tee -a "$REPORT_FILE"
    fi
done

echo "" | tee -a "$REPORT_FILE"
echo "[4/9] Uso de CPU y procesos principales" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"
top -bn1 | head -n 15 | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "[5/9] Uso de memoria RAM" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"
free -h | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "[6/9] Uso de almacenamiento" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"
df -h | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "[7/9] Estado de RAID y LVM" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"

echo "Estado RAID desde /proc/mdstat:" | tee -a "$REPORT_FILE"

if [ -f /proc/mdstat ]; then
    cat /proc/mdstat | tee -a "$REPORT_FILE"
else
    echo "No se encontró /proc/mdstat." | tee -a "$REPORT_FILE"
fi

echo "" | tee -a "$REPORT_FILE"
echo "Physical Volumes:" | tee -a "$REPORT_FILE"
sudo pvs 2>/dev/null | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "Volume Groups:" | tee -a "$REPORT_FILE"
sudo vgs 2>/dev/null | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "Logical Volumes:" | tee -a "$REPORT_FILE"
sudo lvs 2>/dev/null | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "[8/9] Puertos activos" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"
sudo ss -tulnp | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "[9/9] Logs recientes del sistema y contenedores" | tee -a "$REPORT_FILE"
echo "--------------------------------------------------" | tee -a "$REPORT_FILE"

echo "Últimos 30 eventos del sistema:" | tee -a "$REPORT_FILE"
journalctl -n 30 --no-pager | tee -a "$REPORT_FILE"

for container in "${CONTAINERS[@]}"
do
    echo "" | tee -a "$REPORT_FILE"
    echo "Logs recientes del contenedor: $container" | tee -a "$REPORT_FILE"
    echo "--------------------------------------------------" | tee -a "$REPORT_FILE"

    if sudo docker ps -a --format '{{.Names}}' | grep -q "^${container}$"; then
        sudo docker logs --tail 20 "$container" 2>&1 | tee -a "$REPORT_FILE"
    else
        echo "No se encontraron logs porque el contenedor no existe." | tee -a "$REPORT_FILE"
    fi
done

echo "" | tee -a "$REPORT_FILE"
echo "==================================================" | tee -a "$REPORT_FILE"
echo "MONITOREO FINALIZADO" | tee -a "$REPORT_FILE"
echo "Fecha: $(date)" | tee -a "$REPORT_FILE"
echo "Reporte generado en: $REPORT_FILE" | tee -a "$REPORT_FILE"
echo "==================================================" | tee -a "$REPORT_FILE"
