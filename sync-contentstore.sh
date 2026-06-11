#!/bin/bash
# Sync des Alfresco-contentstore via rsync.
# Details und Beispiele stehen in README.md.

print_usage() {
    cat >&2 <<'EOF'
Usage: sync-contentstore.sh [--dry-run|-n] [--test]

Erforderliche Umgebungsvariablen:
  DMS_SOURCE_BASE          (z. B. /srv/<app>/prod/alfresco/alf_data)
  DMS_TARGET_BASE_VORPROD  (z. B. /srv/<app>/vorprod/alfresco/alf_data)

Optional fuer --test:
  DMS_TARGET_BASE_TEST     (z. B. /srv/<app>/test/alfresco/alf_data)

Optional fuer Logging:
  DMS_LOGDIR               (Default: /var/log/dms-sync, Fallback: /tmp)
EOF
}

target_env="vorprod"
dry_run_args=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        -n|--dry-run)
            dry_run_args+=(--dry-run)
            shift
            ;;
        --test)
            target_env="test"
            shift
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        *)
            echo "Unbekannte Option: $1" >&2
            print_usage
            exit 1
            ;;
    esac
done

if ! command -v rsync >/dev/null 2>&1; then
    echo "Fehler: rsync ist nicht installiert oder nicht im PATH." >&2
    exit 1
fi

if [[ -z "${DMS_SOURCE_BASE:-}" || -z "${DMS_TARGET_BASE_VORPROD:-}" ]]; then
    echo "Fehler: Fehlende Pflichtvariablen fuer Quelle/Ziel." >&2
    print_usage
    exit 1
fi

source_base="${DMS_SOURCE_BASE}"
if [[ "${target_env}" == "test" ]]; then
    if [[ -z "${DMS_TARGET_BASE_TEST:-}" ]]; then
        echo "Fehler: --test gesetzt, aber DMS_TARGET_BASE_TEST fehlt." >&2
        print_usage
        exit 1
    fi
    target_base="${DMS_TARGET_BASE_TEST}"
else
    target_base="${DMS_TARGET_BASE_VORPROD}"
fi
backup_dir="${target_base}/backup-deleted/"

# Logdir mit Fallback: ENV -> /var/log -> /tmp
logdir="${DMS_LOGDIR:-/var/log/dms-sync}"
if [[ ! -d "${logdir}" ]] && ! mkdir -p "${logdir}" 2>/dev/null; then
    logdir=/tmp
fi
logfile="${logdir}/sync-contentstore-$(date +%Y%m%d-%H%M%S).log"

{
    echo "Beginn: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Logdatei: ${logfile}"
    echo "---"
    echo "ContentStore  [Quelle: ${source_base}  ->  Ziel: ${target_base}]"
    [[ ${#dry_run_args[@]} -gt 0 ]] && echo "(DRY-RUN - keine Aenderungen werden geschrieben)"
    echo ""

    cd "${source_base}" || exit 1

    rsync \
        -a \
        --bwlimit=1000000 \
        --delete \
        -b \
        --backup-dir="${backup_dir}" \
        --progress \
        --stats \
        "${dry_run_args[@]}" \
        ./contentstore \
        "${target_base}/"

    echo ""
    echo "Done!"
    echo "END: $(date '+%Y-%m-%d %H:%M:%S')"
} 2>&1 | tee -a "${logfile}"

echo ""
echo "Log gespeichert: ${logfile}"
