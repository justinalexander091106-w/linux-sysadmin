#!/usr/bin/env bash
# =============================================================================
# healthcheck.sh - Chequeo rapido del estado de un servidor Linux
#
# Uso:  ./healthcheck.sh [servicio1 servicio2 ...]
#       ./healthcheck.sh ssh cron
#
# Revisa: carga, memoria, discos (alerta si >= UMBRAL_DISCO %), servicios
# indicados (systemd) y ultimos errores del journal. Devuelve codigo 1 si
# hay alguna alerta, para poder usarlo desde cron o una herramienta de
# monitorizacion.
# =============================================================================
set -uo pipefail

UMBRAL_DISCO="${UMBRAL_DISCO:-85}"
ALERTAS=0

titulo() { printf '\n== %s ==\n' "$1"; }
alerta() { echo "  [ALERTA] $*"; ALERTAS=$((ALERTAS + 1)); }

echo "Chequeo de $(hostname) - $(date '+%Y-%m-%d %H:%M')"

titulo "Tiempo encendido y carga"
uptime

titulo "Memoria"
free -h

titulo "Discos"
df -hP -x tmpfs -x devtmpfs | awk 'NR==1 || /^\//'
while read -r uso punto; do
    uso="${uso%\%}"
    if (( uso >= UMBRAL_DISCO )); then
        alerta "$punto al ${uso}%"
    fi
done < <(df -P -x tmpfs -x devtmpfs | awk 'NR>1 && /^\// {print $5, $6}')

if [[ $# -gt 0 ]]; then
    titulo "Servicios"
    for svc in "$@"; do
        if systemctl is-active --quiet "$svc"; then
            echo "  [OK] $svc activo"
        else
            alerta "$svc NO esta activo"
        fi
    done
fi

titulo "Errores del sistema en la ultima hora"
journalctl -p err --since "1 hour ago" --no-pager -q | tail -n 10 || true

titulo "Resultado"
if (( ALERTAS > 0 )); then
    echo "  $ALERTAS alerta(s) encontrada(s)"
    exit 1
fi
echo "  Todo correcto"
