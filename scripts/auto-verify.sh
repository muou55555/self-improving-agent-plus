#!/bin/bash
# 批量验证所有包含 test_command 的知识

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
KNOWLEDGE_BASE="${KNOWLEDGE_BASE:-$HOME/.openclaw/knowledge}"
KNOWLEDGE_DIR="$KNOWLEDGE_BASE"
INDEX_FILE="$KNOWLEDGE_DIR/.index.json"
REPORT_FILE="$KNOWLEDGE_DIR/processed/verification-report-$(date +%Y%m%d).txt"

log_info "Batch verifying knowledge..."

# 初始化统计
TOTAL=0
VERIFIED=0
FAILED=0
SKIPPED=0

# 清空报告
{
  echo "=== Knowledge Verification Report ==="
  echo "Generated: $(date -Iseconds)"
  echo ""
} > "$REPORT_FILE"

# 扫描所有知识文件
FILES=$(find "$KNOWLEDGE_DIR" -name "*.md" -type f ! -name ".index.json" ! -path "*/archived/*" ! -path "*/processed/*")

log_info "Scanning $(echo "$FILES" | wc -l) knowledge files..."

for file in $FILES; do
  ((TOTAL++))

  # 提取 test_command
  TEST_CMD=$(sed -n '/^test_command:/p' "$file" | sed 's/test_command: //' | tr -d '"')

  if [[ -z "$TEST_CMD" ]]; then
    ((SKIPPED++))
    continue
  fi

  log_info "Verifying: $(basename $file)"

  # 执行命令
  OUTPUT=$(eval "$TEST_CMD" 2>&1)
  EXIT_CODE=$?

  # 提取 knowledge_id
  KNOWLEDGE_ID=$(sed -n '/^knowledge_id:/p' "$file" | sed 's/knowledge_id: //' | tr -d '"')

  # 更新验证状态
  if [[ $EXIT_CODE -eq 0 ]]; then
    ((VERIFIED++))
    STATUS="verified"
    log_info "✅ Verified: $KNOWLEDGE_ID"

    # 更新 metadata
    sed -i "/^verification:/,+6d" "$file"
    sed -i "/^---$/a verification:\n  status: \"verified\"\n  verified_by: \"auto-verify.sh\"\n  verified_at: \"$(date -Iseconds)\"\n  verified_method: \"exec_test\"\n  notes: \"Command executed successfully\"" "$file"
  else
    ((FAILED++))
    STATUS="failed"
    log_error "❌ Failed: $KNOWLEDGE_ID"

    # 更新 metadata
    sed -i "/^verification:/,+6d" "$file"
    sed -i "/^---$/a verification:\n  status: \"failed\"\n  verified_by: \"auto-verify.sh\"\n  verified_at: \"$(date -Iseconds)\"\n  verified_method: \"exec_test\"\n  error_code: \"$EXIT_CODE\"\n  error_message: \"$(echo "$OUTPUT" | head -1)\"" "$file"
  fi

  # 记录到报告
  {
    echo "[$STATUS] $KNOWLEDGE_ID"
    echo "  File: $(basename $file)"
    echo "  Command: $TEST_CMD"
    echo "  Exit Code: $EXIT_CODE"
    if [[ $EXIT_CODE -ne 0 ]]; then
      echo "  Error: $(echo "$OUTPUT" | head -3)"
    fi
    echo ""
  } >> "$REPORT_FILE"
done

# 输出汇总
echo ""
echo "=== Verification Summary ==="
echo "┌────────────────────┬──────────┬──────────────┐"
echo "│ Status             │ Count    │ Percentage   │"
echo "├────────────────────┼──────────┼──────────────┤"

if [[ $VERIFIED -gt 0 ]]; then
  PERCENT=$((VERIFIED * 100 / TOTAL))
  printf "│ %-18s │ %8d │ %12d%% │\n" "Verified" "$VERIFIED" "$PERCENT"
fi

if [[ $FAILED -gt 0 ]]; then
  PERCENT=$((FAILED * 100 / TOTAL))
  printf "│ %-18s │ %8d │ %12d%% │\n" "Failed" "$FAILED" "$PERCENT"
fi

if [[ $SKIPPED -gt 0 ]]; then
  PERCENT=$((SKIPPED * 100 / TOTAL))
  printf "│ %-18s │ %8d │ %12d%% │\n" "Skipped" "$SKIPPED" "$PERCENT"
fi

printf "│ %-18s │ %8d │ %12s │\n" "Total" "$TOTAL" "100%"
echo "└────────────────────┴──────────┴──────────────┘"

echo ""
echo "Report saved to: $REPORT_FILE"

log_info "Verification completed: $VERIFIED verified, $FAILED failed, $SKIPPED skipped"