#!/bin/bash
# 工具函数库

WORKSPACE="${WORKSPACE:-/home/ubuntu/.openclaw/workspace-master}"
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# 日志函数
log_info() { echo "[INFO] $(date '+%Y-%m-%d %H:%M:%S') $*"; }
log_warn() { echo "[WARN] $(date '+%Y-%m-%d %H:%M:%S') $*" >&2; }
log_error() { echo "[ERROR] $(date '+%Y-%m-%d %H:%M:%S') $*" >&2; }

# 检查目录是否存在
ensure_dir() {
  mkdir -p "$1"
  log_info "Created directory: $1"
}

# 生成知识 ID
generate_knowledge_id() {
  local prefix="$1"
  local timestamp=$(date +%Y%m%d)
  local random=$(openssl rand -hex 2)
  echo "${prefix}-${timestamp}-${random}"
}