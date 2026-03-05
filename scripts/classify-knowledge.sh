#!/bin/bash
# 自动分类知识到 knowledge/ 目标目录

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
PENDING_DIR="$WORKSPACE/.learnings-plus/pending"
KNOWLEDGE_BASE="${KNOWLEDGE_BASE:-$HOME/.openclaw/knowledge}"
KNOWLEDGE_DIR="$KNOWLEDGE_BASE"

log_info "Classifying pending knowledge..."

# 检查是否有待处理的知识
PENDING_FILES=$(ls "$PENDING_DIR"/*.md 2>/dev/null | wc -l)

if [[ $PENDING_FILES -eq 0 ]]; then
  log_info "No pending knowledge files found"
  exit 0
fi

log_info "Found $PENDING_FILES pending knowledge files"

# 处理每个待审核知识文件
for file in "$PENDING_DIR"/*.md; do
  if [[ ! -f "$file" ]]; then
    continue
  fi

  log_info "Processing: $(basename $file)"

  # 提取元数据
  CATEGORY=$(grep "^category:" "$file" | sed 's/category: //' | tr -d '"')
  AGENT=$(grep "^agent:" "$file" | sed 's/agent: //' | tr -d '"')
  TARGET=$(grep "^target_knowledge:" "$file" | sed 's/target_knowledge: //' | tr -d '"')

  # 确定目标路径
  if [[ -n "$TARGET" ]]; then
    # 优先使用 target_knowledge 字段
    TARGET_DIR=$(dirname "$KNOWLEDGE_DIR/$TARGET")
    TARGET_FILE="$KNOWLEDGE_DIR/$TARGET"
  elif [[ -n "$AGENT" ]]; then
    # 根据 agent 字段分类
    TARGET_DIR="$KNOWLEDGE_DIR/agents/$AGENT"
    TARGET_FILE="$TARGET_DIR/$(basename "$file")"
  elif [[ -n "$CATEGORY" ]]; then
    # 根据 category 字段分类
    case "$CATEGORY" in
      env|config|docs|best-practices)
        TARGET_DIR="$KNOWLEDGE_DIR/global"
        ;;
      *)
        TARGET_DIR="$KNOWLEDGE_DIR/agents"
        ;;
    esac
    TARGET_FILE="$TARGET_DIR/$(basename "$file")"
  else
    # 默认分类到 global
    TARGET_DIR="$KNOWLEDGE_DIR/global"
    TARGET_FILE="$TARGET_DIR/$(basename "$file")"
  fi

  # 确保目标目录存在
  ensure_dir "$TARGET_DIR"

  # 移动文件
  if mv "$file" "$TARGET_FILE"; then
    log_info "✅ Classified: $(basename $file) → $TARGET_FILE"

    # 更新 metadata
    NOW=$(date -Iseconds)
    sed -i "/^created_at:/a promoted_at: \"$NOW\"" "$TARGET_FILE"
    sed -i "/^status:/d" "$TARGET_FILE"
    sed -i "/^---$/a status: \"active\"" "$TARGET_FILE"
  else
    log_error "❌ Failed to classify: $(basename $file)"
  fi
done

log_info "Classification completed"

# 重建索引
log_info "Rebuilding index..."
"$SCRIPT_DIR/index-rebuild.sh"