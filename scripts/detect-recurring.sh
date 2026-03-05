#!/bin/bash
# 检测重复出现的错误/知识点

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"
source "$SCRIPT_DIR/../lib/detect-workspace.sh"

# 自动检测当前 workspace
WORKSPACE="$(detect_workspace)"
LEARNINGS_DIR="$(get_learnings_dir)"

log_info "Detecting recurring patterns in $LEARNINGS_DIR"

# 1. 按 Tags 分组统计
log_info "Analyzing tag patterns..."

TAGS_STATS=$(grep "^### Tags:" "$LEARNINGS_DIR"/*.md 2>/dev/null | \
  sed 's/.*Tags: //' | \
  tr ',' '\n' | \
  sed 's/^ *//;s/ *$//' | \
  sort | uniq -c | sort -rn)

# 输出统计结果
echo ""
echo "=== Tag Frequency Analysis ==="
echo "$TAGS_STATS"
echo ""

# 2. 识别重复出现的标签（出现 >= 2 次）
RECURRING_TAGS=$(echo "$TAGS_STATS" | awk '$1 >= 2 {print $2}')

if [[ -z "$RECURRING_TAGS" ]]; then
  log_info "No recurring patterns found"
  exit 0
fi

log_info "Found recurring patterns:"
echo "$RECURRING_TAGS"
echo ""

# 3. 生成重复检测报告
REPORT_FILE="$LEARNINGS_DIR/processed/recurring-report-$(date +%Y%m%d).txt"
echo "=== Recurring Patterns Report ===" > "$REPORT_FILE"
echo "Generated: $(date -Iseconds)" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "Tag Statistics:" >> "$REPORT_FILE"
echo "$TAGS_STATS" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "Recurring Tags (≥2 occurrences):" >> "$REPORT_FILE"
echo "$RECURRING_TAGS" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "Related Files:" >> "$REPORT_FILE"

# 找出包含这些重复标签的文件
for tag in $RECURRING_TAGS; do
  echo "" >> "$REPORT_FILE"
  echo "--- Tag: $tag ---" >> "$REPORT_FILE"
  grep -l "Tags:.*$tag" "$LEARNINGS_DIR"/*.md 2>/dev/null | while read file; do
    echo "  - $(basename $file)" >> "$REPORT_FILE"
  done
done

log_info "Report saved to: $REPORT_FILE"

# 4. 输出汇总表格
echo ""
echo "=== Summary ==="
echo "┌──────────────────────┬──────────┬────────────┐"
echo "│ 标签                  │ 出现次数 │ 优先级     │"
echo "├──────────────────────┼──────────┼────────────┤"

echo "$TAGS_STATS" | while read count tag; do
  if [[ $count -ge 3 ]]; then
    priority="high"
  elif [[ $count -eq 2 ]]; then
    priority="medium"
  else
    priority="low"
  fi
  printf "│ %-20s │ %8d │ %-10s │\n" "$tag" "$count" "$priority"
done

echo "└──────────────────────┴──────────┴────────────┘"

log_info "Detection completed"