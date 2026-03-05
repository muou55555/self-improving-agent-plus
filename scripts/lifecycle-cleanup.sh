#!/bin/bash
# 清理归档知识

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
KNOWLEDGE_BASE="${KNOWLEDGE_BASE:-$HOME/.openclaw/knowledge}"
KNOWLEDGE_DIR="$KNOWLEDGE_BASE"
ARCHIVED_DIR="$KNOWLEDGE_DIR/archived"
CUTOFF_DAYS=${1:-90}  # 默认 90 天

log_info "Lifecycle cleanup: archiving unused knowledge (>$CUTOFF_DAYS days)"

# 确保归档目录存在
ensure_dir "$ARCHIVED_DIR"

# 计算截止日期
CUTOFF_DATE=$(date -d "$CUTOFF_DAYS days ago" +%Y-%m-%d)
CUTOFF_TIME=$(date -d "$CUTOFF_DAYS days ago" +%s)

echo ""
echo "=== Lifecycle Cleanup ==="
echo "Cutoff Date: $CUTOFF_DATE"
echo "Cutoff Days: $CUTOFF_DAYS"
echo ""

# 统计变量
ARCHIVED_COUNT=0
DEPRECATED_COUNT=0
TOTAL_CHECKED=0

# 1. 扫描所有活跃知识
log_info "Scanning for unused knowledge..."

find "$KNOWLEDGE_DIR" -name "*.md" -type f ! -path "*/archived/*" ! -name ".index.json" ! -path "*/processed/*" | while read file; do
  ((TOTAL_CHECKED++))

  # 提取 last_used_at
  LAST_USED=$(grep "last_used_at:" "$file" | head -1 | sed 's/.*: //' | tr -d '"' | cut -d'T' -f1)

  if [[ -z "$LAST_USED" ]]; then
    # 没有 last_used_at 字段，跳过
    continue
  fi

  # 转换为可比较的日期
  LAST_USED_SEC=$(date -d "$LAST_USED" +%s 2>/dev/null || echo "0")

  # 比较日期
  if [[ "$LAST_USED_SEC" -lt "$CUTOFF_TIME" ]]; then
    # 归档
    ARC_PATH="$ARCHIVED_DIR/$(basename $file)"

    if mv "$file" "$ARC_PATH"; then
      ((ARCHIVED_COUNT++))
      log_info "Archived: $(basename $file) → archived/ (last used: $LAST_USED)"

      # 更新 metadata
      sed -i "/^status:/d" "$ARC_PATH"
      sed -i "/^---$/a status: \"archived\"" "$ARC_PATH"
    fi
  fi
done

# 2. 检查已废弃的知识
log_info "Checking for deprecated knowledge..."

find "$KNOWLEDGE_DIR" -name "*.md" -type f ! -path "*/archived/*" ! -name ".index.json" ! -path "*/processed/*" | while read file; do
  STATUS=$(grep "^status:" "$file" | head -1 | sed 's/.*: //' | tr -d '"')

  if [[ "$STATUS" == "deprecated" ]]; then
    ARC_PATH="$ARCHIVED_DIR/$(basename $file)"

    if mv "$file" "$ARC_PATH"; then
      ((DEPRECATED_COUNT++))
      log_info "Deprecated: $(basename $file) → archived/"
    fi
  fi
done

echo ""
echo "=== Summary ==="
log_info "Total checked: $TOTAL_CHECKED"
log_info "Archived (unused): $ARCHIVED_COUNT"
log_info "Deprecated: $DEPRECATED_COUNT"

# 更新索引
echo ""
log_info "Updating index..."
"$SCRIPT_DIR/index-rebuild.sh"

log_info "Lifecycle cleanup completed"