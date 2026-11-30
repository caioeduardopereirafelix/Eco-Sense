#!/bin/sh
# =====================================================================
# EcoSense - 08 Backup e recuperação do banco MySQL
#
# Estratégia:
#   - Backup FULL diário (mysqldump com transação consistente, rotinas,
#     triggers e eventos), mantido por 30 dias.
#   - Backup INCREMENTAL contínuo pelos binary logs do MySQL
#     (log_bin ligado), copiados a cada hora.
#   - Recuperação: restaura o último full e reaplica os binlogs até o
#     momento desejado (point-in-time recovery).
#
# Uso:
#   sh 08_backup.sh full                 -> gera o backup completo do dia
#   sh 08_backup.sh incremental          -> copia os binlogs fechados
#   sh 08_backup.sh restore ARQUIVO.sql.gz [ATE "AAAA-MM-DD HH:MM:SS"]
#
# Credenciais: use ~/.my.cnf (seção [client]) para não expor senha na linha de comando.
# =====================================================================
set -eu
DB=${DB:-ecosense}
DIR=${BACKUP_DIR:-/var/backups/ecosense}
DATA=$(date +%Y-%m-%d)
mkdir -p "$DIR/full" "$DIR/binlog"

case "${1:-}" in
  full)
    mysqldump --single-transaction --routines --triggers --events \
      --flush-logs --source-data=2 --databases "$DB" | gzip > "$DIR/full/$DB-$DATA.sql.gz"
    find "$DIR/full" -name "$DB-*.sql.gz" -mtime +30 -delete
    echo "Backup completo: $DIR/full/$DB-$DATA.sql.gz"
    ;;
  incremental)
    mysql -e "FLUSH BINARY LOGS"
    BINDIR=$(mysql -N -e "SELECT @@log_bin_basename" | xargs dirname)
    ATUAL=$(mysql -N -e "SHOW BINARY LOG STATUS" 2>/dev/null | cut -f1)
    [ -n "$ATUAL" ] || ATUAL=$(mysql -N -e "SHOW MASTER STATUS" | cut -f1)
    for f in "$BINDIR"/binlog.[0-9]*; do
      n=$(basename "$f")
      [ "$n" = "$ATUAL" ] || [ -e "$DIR/binlog/$n" ] || cp "$f" "$DIR/binlog/"
    done
    echo "Binlogs copiados para $DIR/binlog"
    ;;
  restore)
    ARQ=$2
    gunzip -c "$ARQ" | mysql
    if [ -n "${3:-}" ]; then
      mysqlbinlog --stop-datetime="$3" "$DIR"/binlog/binlog.[0-9]* | mysql
    fi
    echo "Banco restaurado a partir de $ARQ ${3:+até $3}"
    ;;
  *)
    echo "uso: sh 08_backup.sh full | incremental | restore ARQUIVO.sql.gz [\"AAAA-MM-DD HH:MM:SS\"]"
    exit 1
    ;;
esac
