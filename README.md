# dms_tools

Dieses Repository enthält ein operatives Skript: `sync-contentstore.sh`.
Es spiegelt den Alfresco-`contentstore` per `rsync` von einer Quelle in ein Ziel.

## Kurzüberblick

- Standardziel ist `vorprod`, mit `--test` wird auf Testziel umgeschaltet.
- `--dry-run` zeigt nur geplante Änderungen.
- `--delete` bleibt aktiv, Löschungen werden über `backup-deleted/` gepuffert.
- Alle Ausgaben werden in eine timestamp-basierte Logdatei geschrieben.

## Voraussetzungen

- `bash`
- `rsync`
- Lesezugriff auf Quelle und Schreibzugriff auf Ziel

## Konfiguration per Umgebungsvariablen

Das Skript enthält bewusst keine konkreten Infrastrukturpfade mehr.

| Variable | Pflicht | Bedeutung |
|---|---|---|
| `DMS_SOURCE_BASE` | ja | Quellpfad bis inkl. `alf_data` |
| `DMS_TARGET_BASE_VORPROD` | ja | Vorprod-Zielpfad bis inkl. `alf_data` |
| `DMS_TARGET_BASE_TEST` | nur bei `--test` | Test-Zielpfad bis inkl. `alf_data` |
| `DMS_LOGDIR` | nein | Log-Verzeichnis (Default: `/var/log/dms-sync`, Fallback: `/tmp`) |

## Verwendung

```bash
./sync-contentstore.sh [--dry-run|-n] [--test]
```

## Beispiel

```bash
export DMS_SOURCE_BASE="/srv/<app>/prod/alfresco/alf_data"
export DMS_TARGET_BASE_VORPROD="/srv/<app>/vorprod/alfresco/alf_data"
export DMS_TARGET_BASE_TEST="/srv/<app>/test/alfresco/alf_data"

./sync-contentstore.sh --dry-run
./sync-contentstore.sh --test
```

## Logging

- Dateiname: `sync-contentstore-YYYYMMDD-HHMMSS.log`
- Jede Ausführung erzeugt eine eigene Logdatei.

## Schnellcheck

```bash
bash -n sync-contentstore.sh
```


