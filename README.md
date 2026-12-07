# Administración de sistemas Linux con Bash

Scripts para tareas habituales en servidores Linux (probados en Ubuntu Server LTS), pensados para el servidor `LNX-01` de mi [homelab](https://github.com/justinalexander091106-w/homelab).

| Script | Qué hace |
|---|---|
| [`backup.sh`](scripts/backup.sh) | Copia comprimida `.tar.gz` de las carpetas indicadas, verifica que se puede leer y borra las copias de más de 7 días |
| [`healthcheck.sh`](scripts/healthcheck.sh) | Estado del servidor: carga, memoria, discos con alerta por umbral, servicios de systemd y errores recientes del journal |

## Uso

```bash
chmod +x scripts/*.sh

# Copia de /etc y /home
sudo ./scripts/backup.sh /etc /home

# Chequeo comprobando que ssh y cron están activos
./scripts/healthcheck.sh ssh cron
```

### Programar la copia con cron (todos los días a las 02:00)

```bash
sudo crontab -e
0 2 * * * /opt/scripts/backup.sh /etc /home >> /var/log/backup.log 2>&1
```

## Decisiones de diseño

- **`set -euo pipefail`:** el script se detiene ante cualquier error en vez de seguir y generar una copia incompleta.
- **Verificación de la copia:** una copia que no se ha comprobado no es una copia; se valida con `tar -tzf`.
- **Rotación:** se limita el espacio usado borrando copias antiguas.
- **Códigos de salida:** `healthcheck.sh` devuelve `1` si hay alertas, para integrarlo en cron o en una herramienta de monitorización.
- **Configurable por variables:** `DESTINO`, `DIAS_RETENCION` y `UMBRAL_DISCO` se cambian sin editar el script.

> *En una empresa*, además de esta copia local se aplicaría la regla **3-2-1**: tres copias, en dos soportes distintos y una fuera de la oficina.
