#!/usr/bin/env bash
# =============================================================================
# backup.sh - Copia de seguridad comprimida de carpetas con rotacion
#
# Uso:   sudo ./backup.sh /etc /home /var/www
# Cron:  0 2 * * * /opt/scripts/backup.sh /etc /home >> /var/log/backup.log 2>&1
#
# - Crea un .tar.gz por ejecucion en $DESTINO con fecha y hora en el nombre.
# - Comprueba que el archivo generado se puede leer (tar -tzf).
# - Borra las copias con mas de $DIAS_RETENCION dias.
# =============================================================================
set -euo pipefail

DESTINO="${DESTINO:-/var/backups/lab}"
DIAS_RETENCION="${DIAS_RETENCION:-7}"
FECHA="$(date +%Y-%m-%d_%H%M)"
ARCHIVO="${DESTINO}/backup_$(hostname)_${FECHA}.tar.gz"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }

if [[ $# -eq 0 ]]; then
    echo "Uso: $0 <carpeta1> [carpeta2 ...]" >&2
    exit 1
fi

mkdir -p "$DESTINO"

log "Inicio de la copia: $*"
tar -czf "$ARCHIVO" "$@" 2>/dev/null || {
    log "ERROR: fallo al crear $ARCHIVO"
    exit 2
}

# Verificacion: si el archivo esta corrupto, tar -t falla
if tar -tzf "$ARCHIVO" > /dev/null; then
    log "OK: $ARCHIVO ($(du -h "$ARCHIVO" | cut -f1))"
else
    log "ERROR: la copia $ARCHIVO no se puede leer"
    exit 3
fi

# Rotacion: elimina copias antiguas
BORRADAS=$(find "$DESTINO" -name 'backup_*.tar.gz' -mtime +"$DIAS_RETENCION" -print -delete | wc -l)
log "Rotacion: $BORRADAS copia(s) con mas de $DIAS_RETENCION dias eliminada(s)"
