#!/bin/bash
# 索引重建脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
KNOWLEDGE_BASE="${KNOWLEDGE_BASE:-$HOME/.openclaw/knowledge}"
KNOWLEDGE_DIR="$KNOWLEDGE_BASE"
INDEX_FILE="$KNOWLEDGE_DIR/.index.json"

log_info "Rebuilding index..."

# 初始化索引
jq -n '{
  version: "1.0",
  last_updated: now,
  total_count: 0,
  by_category: {},
  by_agent: {},
  by_status: {},
  entries: []
}' > "$INDEX_FILE"

# 扫描知识文件
FILES=$(find "$KNOWLEDGE_DIR" -name "*.md" -type f ! -name ".index.json" ! -path "*/archived/*")

for file in $FILES; do
  log_info "Processing: $(basename $file)"

  # 提取元数据（简化版）
  TITLE=$(sed -n '/^title:/p' "$file" | sed 's/title: //' | tr -d '"' || echo "Unknown")
  CATEGORY=$(sed -n '/^category:/p' "$file" | sed 's/category: //' | tr -d '"' || echo "uncategorized")
  AGENT=$(sed -n '/^agent:/p' "$file" | sed 's/agent: //' | tr -d '"' || echo "unknown")
  STATUS=$(sed -n '/^status:/p' "$file" | sed 's/status: //' | tr -d '"' || echo "active")

  # 添加到索引
  jq --arg title "$TITLE" \
     --arg cat "$CATEGORY" \
     --arg agent "$AGENT" \
     --arg status "$STATUS" \
     --arg file "$file" \
     '.entries += [{
       title: $title,
       category: $cat,
       agent: $agent,
       status: $status,
       file_path: $file
     }] | .total_count += 1 |
     .by_category[$cat] += 1 |
     .by_agent[$agent] += 1 |
     .by_status[$status] += 1' "$INDEX_FILE" > "${INDEX_FILE}.tmp"

  mv "${INDEX_FILE}.tmp" "$INDEX_FILE"
done

log_info "Index rebuilt: $(jq '.total_count' $INDEX_FILE) entries"