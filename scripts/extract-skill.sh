#!/bin/bash
# 技能提取脚本（从学习记录中提取可复用技能）

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
LEARNINGS_DIR="$WORKSPACE/.learnings-plus"
SKILLS_DIR="$WORKSPACE/skills"

log_info "Extracting skills from learnings..."

# 检查参数
LEARNING_ID="${1:-}"

if [[ -z "$LEARNING_ID" ]]; then
  log_error "Usage: $0 <learning_id>"
  echo ""
  echo "Example:"
  echo "  $0 LRN-20250305-001"
  exit 1
fi

# 查找学习记录文件
LEARNING_FILE=$(find "$LEARNINGS_DIR" -name "*${LEARNING_ID}*" -type f 2>/dev/null | head -1)

if [[ -z "$LEARNING_FILE" ]]; then
  log_error "Learning file not found: $LEARNING_ID"
  exit 1
fi

log_info "Found: $LEARNING_FILE"

# 提取学习记录内容
# 检查是否已标记为 promoted_to_skill
STATUS=$(grep "^Status:" "$LEARNING_FILE" | head -1 | sed 's/.*: //' | tr -d ' ')

if [[ "$STATUS" == "promoted_to_skill" ]]; then
  log_warn "This learning has already been promoted to a skill"
  exit 0
fi

# 提取关键信息
SUMMARY=$(sed -n '/### Summary/,/^###/p' "$LEARNING_FILE" | sed '1d;$d' | sed 's/^$//' | head -5 | tr '\n' ' ')
ROOT_CAUSE=$(sed -n '/### Root Cause/,/^###/p' "$LEARNING_FILE" | sed '1d;$d' | sed 's/^$//' | head -3 | tr '\n' ' ')
SOLUTION=$(sed -n '/### Solution/,/^###/p' "$LEARNING_FILE" | sed '1d;$d' | sed 's/^$//' | head -10)
LESSONS=$(sed -n '/### Lessons Learned/,/^###/p' "$LEARNING_FILE" | sed '1d;$d' | sed 's/^$//' | head -5)

# 生成技能名称（从摘要中提取）
SKILL_NAME=$(echo "$SUMMARY" | sed 's/[^a-zA-Z0-9]/-/g' | tr '[:upper:]' '[:lower:]' | sed 's/--*/-/g' | sed 's/^-\|-$//g' | head -c 50)
SKILL_DIR="$SKILLS_DIR/$SKILL_NAME"

# 检查技能目录是否已存在
if [[ -d "$SKILL_DIR" ]]; then
  log_error "Skill directory already exists: $SKILL_DIR"
  exit 1
fi

# 创建技能目录
ensure_dir "$SKILL_DIR"
ensure_dir "$SKILL_DIR/scripts"

log_info "Creating skill: $SKILL_NAME"

# 生成 SKILL.md
cat > "$SKILL_DIR/SKILL.md" << EOF
# $SKILL_NAME

> **Extracted from:** $LEARNING_ID
> **Extracted at:** $(date -Iseconds)

## Description

$SUMMARY

## Problem

$ROOT_CAUSE

## Solution

$SOLUTION

## Lessons Learned

$LESSONS

## Usage

<!-- Add usage instructions here -->

## Requirements

<!-- Add requirements here -->

## Configuration

<!-- Add configuration instructions here -->

## Scripts

<!-- Add script descriptions here -->

## Examples

<!-- Add examples here -->
EOF

# 生成 SKILL.md.template（可选）
cat > "$SKILL_DIR/SKILL.md.template" << EOF
# $SKILL_NAME

> **Template for skill implementation**

## Description

<!-- Describe the skill purpose and use cases -->

## Activation

When to activate this skill:
- <!-- Condition 1 -->
- <!-- Condition 2 -->

## Workflow

1. <!-- Step 1 -->
2. <!-- Step 2 -->
3. <!-- Step 3 -->

## Scripts

| Script | Description |
|--------|-------------|
| <!-- script name --> | <!-- description -->

## Configuration

<!-- Add configuration options -->

## Examples

<!-- Add code examples -->
EOF

# 生成 README.md
cat > "$SKILL_DIR/README.md" << EOF
# $SKILL_NAME

## Quick Start

\`\`\`bash
# Add quick start instructions here
\`\`\`

## Documentation

See [SKILL.md](SKILL.md) for full documentation.

## Installation

\`\`\`bash
# Add installation instructions here
\`\`\`

## Examples

\`\`\`bash
# Add examples here
\`\`\`

## Contributing

<!-- Add contributing guidelines -->
EOF

log_info "✅ Skill created: $SKILL_DIR"
log_info ""
log_info "Files created:"
echo "  - $SKILL_DIR/SKILL.md"
echo "  - $SKILL_DIR/SKILL.md.template"
echo "  - $SKILL_DIR/README.md"
echo "  - $SKILL_DIR/scripts/"

# 更新学习记录状态
echo "" >> "$LEARNING_FILE"
echo "### Promotion" >> "$LEARNING_FILE"
echo "**Promoted to skill:** $SKILL_NAME" >> "$LEARNING_FILE"
echo "**Promoted at:** $(date -Iseconds)" >> "$LEARNING_FILE"
echo "**Skill directory:** $SKILL_DIR" >> "$LEARNING_FILE"

# 更新状态
sed -i "s/^Status: .*/Status: promoted_to_skill/" "$LEARNING_FILE"

log_info ""
log_info "✅ Learning record updated: $LEARNING_FILE"
log_info "Status changed to: promoted_to_skill"

echo ""
log_info "Skill extraction completed!"
echo ""
echo "Next steps:"
echo "1. Review and edit $SKILL_DIR/SKILL.md"
echo "2. Add implementation scripts to $SKILL_DIR/scripts/"
echo "3. Test the skill"
echo "4. Publish to ClawHub (optional)"