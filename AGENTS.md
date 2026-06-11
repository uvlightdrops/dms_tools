# AGENTS.md

## Projektüberblick
- Dieses Repository enthält aktuell **ein operatives Shell-Skript**: `sync-contentstore.sh`.
- Zweck: Spiegelung von Alfresco-`contentstore` von **Produktion** nach **Vorproduktion** (oder optional **Test**).
- Datenfluss laut Skript:
  - Quelle: `${DMS_SOURCE_BASE}/contentstore`
  - Ziel: `${DMS_TARGET_BASE_VORPROD}/contentstore` oder `${DMS_TARGET_BASE_TEST}/contentstore` (abhängig von `--test`)
  - Gelöschte Zieldateien landen in: `<ziel>/backup-deleted/`
  - **Logging:** Alle Ausgaben werden automatisch in Logdateien mit Timestamps geschrieben:
    - Standard: `${DMS_LOGDIR:-/var/log/dms-sync}/sync-contentstore-YYYYMMDD-HHMMSS.log`
    - Fallback: `/tmp/sync-contentstore-YYYYMMDD-HHMMSS.log`

## Architektur- und Betriebslogik (wichtig für Änderungen)
- Es gibt keine Anwendungsschichten; die "Architektur" ist ein direkter Filesystem-Transfer per `rsync`.
- Das Skript wechselt vor dem Sync explizit ins Quellverzeichnis (`cd "${DMS_SOURCE_BASE}"`) und synchronisiert dann relativ mit `./contentstore`.
- `--delete` ist bewusst gesetzt: Ziel soll exakt dem Quellzustand folgen.
- `-b --backup-dir=.../backup-deleted/` puffert Löschungen als Safety-Net.
- `--bwlimit=1000000` begrenzt Bandbreite und ist Teil des produktiven Betriebsverhaltens.
- **Logging:** Alle Operationen (inklusive Fehler) werden automatisch geloggt, um Verfolgung nach Connection-Abbruch zu ermöglichen.

## Kommandozeilen-Interface
Das Skript unterstützt kombinierbare Flags:
- `sync-contentstore.sh` → Standardlauf (Prod → Vorprod)
- `sync-contentstore.sh --test` → Zielumgebung auf Test setzen
- `sync-contentstore.sh --dry-run` oder `-n` → Simulationslauf (kein rsync --delete)
- `sync-contentstore.sh --test --dry-run` → Kombination möglich

Umgebungsvariablen:
- `DMS_SOURCE_BASE` → Pflicht, Quellpfad bis `alf_data`
- `DMS_TARGET_BASE_VORPROD` → Pflicht, Zielpfad bis `alf_data` fuer Standardlauf
- `DMS_TARGET_BASE_TEST` → Pflicht nur bei `--test`
- `DMS_LOGDIR` → Optionales Logverzeichnis (Default: `/var/log/dms-sync`, fallback: `/tmp`)

## Projektkonventionen (aus bestehendem Code abgeleitet)
- Shell: `#!/bin/bash` verwenden; keine Annahme über andere Shells einführen.
- Konkrete Infrastrukturpfade nicht im Skript hart kodieren; per Umgebungsvariablen injizieren.
- Argument-Parsing: `while`-Loop mit `case` für kombinierbare Flags; bei unbekannten Argumenten `exit 1`.
- Logging: Subshell mit `tee -a` für dual-Channel (Konsole + Logdatei); Timestamps im Dateinamen (YYYYMMDD-HHMMSS).
- Nutzer-Feedback: Explizite Ausgaben mit Quelle/Ziel, Dry-Run-Hinweis, Logdatei-Pfad am Ende.

## Arbeitsweise für AI-Agents in diesem Repo
- Vor jeder Änderung den Impact von `rsync --delete` und Backup-Pfad bewerten.
- Bei Funktionsänderungen immer den exakten Datenfluss Quelle→Ziel dokumentieren.
- Argument-Parsing zu erhalten/erweitern (kombinierbare Flags, not `case "${1:-}"`).
- **Logging-Modell beachten:** Alle neuen Funktionen sollten über die existierende Subshell-mit-tee-Struktur laufen, damit sie automatisch geloggt werden.
- Wenn du Robustheit erhöhst (z. B. Fehler-Checks), bestehende Semantik von `rsync` unverändert lassen, außer explizit angefordert.
- Keine "allgemeinen" Build-/Test-Anweisungen erfinden: Es gibt aktuell kein Build-System und keine Tests im Repo.

## Relevante Dateien
- `sync-contentstore.sh`: einzige Quelle für Betriebslogik, Pfade und `rsync`-Optionen.
- `README.md`: Benutzerfreundliche Dokumentation mit Beispielen.
- `AGENTS.md`: Diese Datei – Anleitung für AI-Ausführungen.

## Verifikation (manuell)
- Syntax prüfen:
  - `bash -n sync-contentstore.sh`
- Logfile-Erstellung testen:
  - `./sync-contentstore.sh` ausführen
  - `tail -f /tmp/sync-contentstore-*.log` anschauen (z. B. nach SSH-Disconnect erneut aufrufen)
- Trockenlauf mit `--dry-run`:
  - `./sync-contentstore.sh --dry-run` – zeigt, was übertragen würde, ohne tatsächlich zu löschen.


