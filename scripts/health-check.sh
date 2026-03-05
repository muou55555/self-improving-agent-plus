#!/bin/bash
# 健康检查脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
KNOWLEDGE_BASE="${KNOWLEDGE_BASE:-$HOME/.openclaw/knowledge}"
INDEX_FILE="$KNOWLEDGE_BASE/.index.json"

echo "=== Self-Improving-Plus Health Check ==="
echo ""

# 1. 检查目录结构
log_info "Checking directory structure..."

REQUIRED_DIRS=(
  "$WORKSPACE/.learnings-plus"
  "$WORKSPACE/.learnings-plus/pending"
  "$KNOWLEDGE_BASE"
  "$KNOWLEDGE_BASE/global"
  "$KNOWLEDGE_BASE/agents"
)

for dir in "${REQUIRED_DIRS[@]}"; do
  if [[ -d "$dir" ]]; then
    echo "✅ $dir"
  else
    echo "❌ $dir (missing)"
  fi
done

echo ""

# 2. 检查索引
log_info "Checking index..."
if [[ -f "$INDEX_FILE" ]]; then
  TOTAL=$(jq '.total_count' "$INDEX_FILE" 2>/dev/null || echo "0")
  echo "✅ Index exists: $TOTAL entries"
else
  echo "❌ Index missing"
fi

echo ""

# 3. 检查脚本可执行性
log_info "Checking scripts..."
SCRIPTS=(
  "$SCRIPT_DIR/smart-search.sh"
  "$SCRIPT_DIR/analyze-patterns.sh"
  "$SCRIPT_DIR/verify-command.sh"
  "$SCRIPT_DIR/index-rebuild.sh"
)

for script in "${SCRIPTS[@]}"; do
  if [[ -x "$script" ]]; then
    echo "✅ $(basename $script)"
  else
    echo "⚠️  $(basename $script) (not executable)"
  fi
done

echo ""
log_info "Health check completed"