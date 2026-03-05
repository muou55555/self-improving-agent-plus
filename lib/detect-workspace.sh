#!/bin/bash
# Workspace 自动检测工具
# 用于检测当前 agent 的 workspace

# 检测当前 workspace
detect_workspace() {
  # 方法 1：如果提供了 WORKSPACE 环境变量，使用它
  if [[ -n "$WORKSPACE" && -d "$WORKSPACE" && -f "$WORKSPACE/IDENTITY.md" ]]; then
    echo "$WORKSPACE"
    return 0
  fi
  
  # 方法 2：从当前工作目录检测
  if [[ -f "$PWD/IDENTITY.md" ]]; then
    echo "$PWD"
    return 0
  fi
  
  # 方法 3：从 PWD 提取 workspace 名称
  if [[ "$PWD" =~ /workspace-([^/]+) ]]; then
    local agent_name="${BASH_REMATCH[1]}"
    local detected_path="$HOME/.openclaw/workspace-$agent_name"
    
    if [[ -d "$detected_path" && -f "$detected_path/IDENTITY.md" ]]; then
      echo "$detected_path"
      return 0
    fi
  fi
  
  # 方法 4：从父级目录查找
  local current_path="$PWD"
  while [[ "$current_path" != "$HOME" && "$current_path" != "/" ]]; do
    if [[ -f "$current_path/IDENTITY.md" ]]; then
      echo "$current_path"
      return 0
    fi
    current_path="$(dirname "$current_path")"
  done
  
  # 方法 5：默认使用 workspace-master
  local default="$HOME/.openclaw/workspace-master"
  if [[ -d "$default" ]]; then
    echo "$default"
    return 0
  fi
  
  # 方法 6：如果都找不到，返回当前目录的 workspace-* 父级
  if [[ "$PWD" =~ ^/home/ubuntu/\.openclaw/workspace-[^/]+ ]]; then
    echo "$PWD"
    return 0
  fi
  
  echo "$HOME/.openclaw/workspace-master"
  return 1
}

# 获取学习记录目录
get_learnings_dir() {
  local workspace="${1:-$(detect_workspace)}"
  echo "$workspace/.learnings-plus"
}

# 获取当前 agent 名称
get_current_agent() {
  local workspace="${1:-$(detect_workspace)}"
  
  # 从 workspace 路径提取 agent 名称
  if [[ "$workspace" =~ /workspace-([^/]+)$ ]]; then
    local agent_name="${BASH_REMATCH[1]}"
    case "$agent_name" in
      "tech")
        echo "tech-bot"
        ;;
      "data")
        echo "data-bot"
        ;;
      "finance")
        echo "finance-bot"
        ;;
      "life")
        echo "life-bot"
        ;;
      "writer")
        echo "writer-bot"
        ;;
      "master"|"main")
        echo "master-bot"
        ;;
      *)
        echo "$agent_name-bot"
        ;;
    esac
  else
    echo "unknown"
  fi
}

# 获取知识库目录（固定为全局）
get_knowledge_dir() {
  echo "$HOME/.openclaw/knowledge"
}

# 获取 agent 对应的知识子目录
get_agent_knowledge_dir() {
  local agent="${1:-$(get_current_agent)}"
  local knowledge_dir="$(get_knowledge_dir)"
  
  case "$agent" in
    "tech-bot")
      echo "$knowledge_dir/agents/tech"
      ;;
    "data-bot")
      echo "$knowledge_dir/agents/data"
      ;;
    "finance-bot")
      echo "$knowledge_dir/agents/finance"
      ;;
    "life-bot")
      echo "$knowledge_dir/agents/life"
      ;;
    "writer-bot")
      echo "$knowledge_dir/agents/writer"
      ;;
    "master-bot")
      echo "$knowledge_dir/agents/master"
      ;;
    *)
      echo "$knowledge_dir/global"
      ;;
  esac
}

# 调试信息
debug_workspace_info() {
  echo "=== Workspace Detection Debug ==="
  echo "PWD: $PWD"
  echo "WORKSPACE env: ${WORKSPACE:-not set}"
  echo "Detected workspace: $(detect_workspace)"
  echo "Learnings dir: $(get_learnings_dir)"
  echo "Current agent: $(get_current_agent)"
  echo "Knowledge dir: $(get_knowledge_dir)"
  echo "Agent knowledge dir: $(get_agent_knowledge_dir)"
  echo "============================="
}

# 如果直接执行此脚本，显示调试信息
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  debug_workspace_info
fi