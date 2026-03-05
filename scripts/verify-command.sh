#!/bin/bash
# 命令验证脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

KNOWLEDGE_FILE="${1:-}"

if [[ -z "$KNOWLEDGE_FILE" ]]; then
  log_error "Usage: $0 <knowledge_file.md>"
  exit 1
fi

if [[ ! -f "$KNOWLEDGE_FILE" ]]; then
  log_error "File not found: $KNOWLEDGE_FILE"
  exit 1
fi

log_info "Verifying: $KNOWLEDGE_FILE"

# 提取 test_command（如果有）
TEST_CMD=$(sed -n '/^test_command:/p' "$KNOWLEDGE_FILE" | sed 's/test_command: //' | tr -d '"')

if [[ -z "$TEST_CMD" ]]; then
  log_info "No test_command found in metadata, skipping"
  exit 0
fi

log_info "Executing: $TEST_CMD"

# 执行命令
OUTPUT=$(eval "$TEST_CMD" 2>&1)
EXIT_CODE=$?

if [[ $EXIT_CODE -eq 0 ]]; then
  log_info "✅ Command executed successfully"
  echo "Output: $OUTPUT"
else
  log_error "❌ Command failed with exit code: $EXIT_CODE"
  echo "Error: $OUTPUT"
fi