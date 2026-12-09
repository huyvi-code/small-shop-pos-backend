#!/usr/bin/env bash
# Daily automated PostgreSQL backup script (RPO <= 24h, retention 30 days)
set -euo pipefail

BACKUP_DIR="${BACKUP_DIR:-/var/backups/shop-pos}"
DB_CONTAINER="${DB_CONTAINER:-shop-pos-postgres}"
DB_NAME="${DB_NAME:-small_shop_pos}"
DB_USER="${DB_USER:-postgres}"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
OUT_FILE="${BACKUP_DIR}/shop_pos_${TIMESTAMP}.sql.gz"

mkdir -p "${BACKUP_DIR}"
docker exec "${DB_CONTAINER}" pg_dump -U "${DB_USER}" "${DB_NAME}" | gzip > "${OUT_FILE}"
sha256sum "${OUT_FILE}" > "${OUT_FILE}.sha256"

# Giữ lại bản sao lưu 30 ngày gần nhất
find "${BACKUP_DIR}" -type f -name "shop_pos_*.sql.gz*" -mtime +30 -delete
echo "[OK] Backup created: ${OUT_FILE}"
