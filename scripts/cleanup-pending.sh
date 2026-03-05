#!/bin/bash
# 清理过期的待审核知识

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
PENDING_DIR="$WORKSPACE/.learnings-plus/pending"
MAX_AGE_DAYS=${1:-7}  # 默认 7 天

log_info "Cleaning up pending knowledge (>$MAX_AGE_DAYS days old)"

# 检查目录是否存在
if [[ ! -d "$PENDING_DIR" ]]; then
  log_info "Pending directory does not exist: $PENDING_DIR"
  exit 0
fi

# 计算截止时间
CUTOFF_TIME=$(date -d "$MAX_AGE_DAYS days ago" +%s)

# 统计变量
DELETED_COUNT=0
TOTAL_COUNT=$(ls "$PENDING_DIR"/*.md 2>/dev/null | wc -l)

if [[ $TOTAL_COUNT -eq 0 ]]; then
  log_info "No pending knowledge files found"
  exit 0
fi

log_info "Found $TOTAL_COUNT pending knowledge files"
echo ""
echo "=== Pending Knowledge Cleanup ==="
echo "Max Age: $MAX_AGE_DAYS days"
echo ""

# 扫描待审核文件
find "$PENDING_DIR" -name "*.md" -type f | while read file; do
  # 获取文件修改时间
  FILE_TIME=$(stat -c %Y "$file")

  if [[ "$FILE_TIME" -lt "$CUTOFF_TIME" ]]; then
    # 删除过期文件
    FILE_AGE_DAYS=$(( ($(date +%s) - FILE_TIME) / 86400 ))
    log_info "Deleting: $(basename $file) (${FILE_AGE_DAYS} days old)"

    if rm "$file"; then
      ((DELETED_COUNT++))
    else
      log_error "Failed to delete: $(basename $file)"
    fi
  fi
done

echo ""
echo "=== Summary ==="
log_info "Deleted: $DELETED_COUNT files"
log_info "Remaining: $((TOTAL_COUNT - DELETED_COUNT)) files"
log_info "Cleanup completed"