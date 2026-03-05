#!/bin/bash
# 模式识别脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"
source "$SCRIPT_DIR/../lib/detect-workspace.sh"

# 自动检测当前 workspace
WORKSPACE="$(detect_workspace)"
LEARNINGS_DIR="$(get_learnings_dir)"
PENDING_DIR="$LEARNINGS_DIR/pending"

ensure_dir "$PENDING_DIR"

log_info "Analyzing patterns in $LEARNINGS_DIR"

# 统计标签出现频率
TAGS_STATS=$(grep "^### Tags:" "$LEARNINGS_DIR"/*.md 2>/dev/null | \
  sed 's/.*Tags: //' | \
  tr ',' '\n' | \
  sort | uniq -c | sort -rn)

log_info "Tag frequency:"
echo "$TAGS_STATS"

# 找出高频标签（出现 >= 2 次）
HIGH_FREQ_TAGS=$(echo "$TAGS_STATS" | awk '$1 >= 2 {print $2}')

if [[ -z "$HIGH_FREQ_TAGS" ]]; then
  log_info "No recurring patterns found"
  exit 0
fi

log_info "Found recurring patterns:"
echo "$HIGH_FREQ_TAGS"