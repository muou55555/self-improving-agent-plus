#!/bin/bash
# 智能检索脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

QUERY="${1:-}"
AGENT="${2:-auto}"
WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
NODE_PATH="${NODE_PATH:-/home/ubuntu/.nvm/versions/node/v24.13.1/bin/node}"

if [[ -z "$QUERY" ]]; then
  log_error "Usage: $0 \"query\" [agent]"
  exit 1
fi

log_info "Query: $QUERY"
log_info "Agent: $AGENT"

# 识别话题
RESULT=$($NODE_PATH "$SCRIPT_DIR/topic-mapper.js" "$QUERY" "$AGENT")
HAS_TOPIC=$(echo "$RESULT" | jq -r '.hasTopic')

if [[ "$HAS_TOPIC" == "false" ]]; then
  log_warn "No clear topic detected, falling back to global search"
  echo '{"fallback": true, "reason": "no_topic"}'
else
  log_info "Topic detected: $(echo "$RESULT" | jq -r '.topics[0].name')"
  echo "$RESULT"
fi