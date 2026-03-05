#!/bin/bash
# 快速验证 pending 中的知识并移动到正式目录
# 用法: ~/quick-verify.sh

set -e

# 配置
KNOWLEDGE_DIR="$HOME/.openclaw/knowledge"
PENDING_DIR="$KNOWLEDGE_DIR/pending"
SKILLS_DIR="$HOME/.openclaw/skills/self-improving-agent-plus"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 工具函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查目录是否存在
check_dirs() {
    if [[ ! -d "$PENDING_DIR" ]]; then
        log_error "Pending directory not found: $PENDING_DIR"
        exit 1
    fi

    if [[ ! -d "$SKILLS_DIR" ]]; then
        log_error "Skills directory not found: $SKILLS_DIR"
        exit 1
    fi
}

# 列出 pending 中的知识
list_pending() {
    echo ""
    echo -e "${BLUE}=== Pending Knowledge ===${NC}"
    echo ""

    local count=0
    for file in "$PENDING_DIR"/*.md; do
        if [[ -f "$file" ]]; then
            ((count++))
            local basename=$(basename "$file")
            local title=$(grep "^title:" "$file" | sed 's/title: //' | tr -d '"' || echo "Unknown")
            echo "  [$count] $basename"
            echo "      Title: $title"
            echo ""
        fi
    done

    if [[ $count -eq 0 ]]; then
        log_warn "No pending knowledge files found"
        return 1
    fi

    return 0
}

# 批量验证所有 pending 知识
verify_all() {
    log_info "Starting batch verification..."

    cd "$SKILLS_DIR"

    # 检查 pending 目录是否为空
    if [[ $(ls "$PENDING_DIR"/*.md 2>/dev/null | wc -l) -eq 0 ]]; then
        log_warn "No pending knowledge files to verify"
        return
    fi

    # 运行批量验证
    ./scripts/auto-verify.sh

    log_success "Batch verification completed"
}

# 验证单个知识并移动到正式目录
verify_single() {
    local filename="$1"

    if [[ ! -f "$PENDING_DIR/$filename" ]]; then
        log_error "File not found: $PENDING_DIR/$filename"
        return 1
    fi

    log_info "Processing: $filename"

    # 读取知识信息
    local knowledge_id=$(grep "^knowledge_id:" "$PENDING_DIR/$filename" | sed 's/knowledge_id: //' | tr -d '"')
    local title=$(grep "^title:" "$PENDING_DIR/$filename" | sed 's/title: //' | tr -d '"')
    local agent=$(grep "^agent:" "$PENDING_DIR/$filename" | sed 's/agent: //' | tr -d '"')
    local category=$(grep "^category:" "$PENDING_DIR/$filename" | sed 's/category: //' | tr -d '"')

    echo ""
    echo "Knowledge Information:"
    echo "  ID: ${knowledge_id:-Unknown}"
    echo "  Title: ${title:-Unknown}"
    echo "  Agent: ${agent:-Unknown}"
    echo "  Category: ${category:-Unknown}"
    echo ""

    # 询问验证方式
    echo "Verification Options:"
    echo "  1) Run auto-verify (recommended)"
    echo "  2) Mark as verified (manual)"
    echo "  3) Skip verification (move directly)"
    echo ""
    read -p "Select option (1-3): " verify_option

    case $verify_option in
        1)
            log_info "Running auto-verify..."
            cd "$SKILLS_DIR"
            ./scripts/verify-command.sh "$PENDING_DIR/$filename" || true
            ;;
        2)
            log_info "Marking as verified..."
            add_verification_mark "$PENDING_DIR/$filename"
            ;;
        3)
            log_warn "Skipping verification..."
            ;;
        *)
            log_error "Invalid option"
            return 1
            ;;
    esac

    echo ""

    # 询问目标目录
    echo "Select target directory:"
    echo "  1) global"
    echo "  2) agents/master"
    echo "  3) agents/tech"
    echo "  4) agents/data"
    echo "  5) agents/writer"
    echo "  6) agents/life"
    echo "  7) agents/finance"
    echo ""
    echo "  [Auto-suggested based on agent/category]"
    echo ""

    # 自动建议
    local suggested_dir=""
    if [[ "$agent" == "master-bot" ]]; then
        suggested_dir="agents/master"
    elif [[ "$agent" == "tech-bot" ]]; then
        suggested_dir="agents/tech"
    elif [[ "$agent" == "data-bot" ]]; then
        suggested_dir="agents/data"
    elif [[ "$agent" == "writer-bot" ]]; then
        suggested_dir="agents/writer"
    elif [[ "$agent" == "life-bot" ]]; then
        suggested_dir="agents/life"
    elif [[ "$agent" == "finance-bot" ]]; then
        suggested_dir="agents/finance"
    elif [[ "$category" == "env" || "$category" == "discord" ]]; then
        suggested_dir="global"
    fi

    if [[ -n "$suggested_dir" ]]; then
        log_info "Auto-suggested: $suggested_dir"
    fi

    read -p "Enter choice (1-7) or press Enter for auto-suggested: " dir_choice

    local target_dir=""
    if [[ -z "$dir_choice" && -n "$suggested_dir" ]]; then
        target_dir="$suggested_dir"
        log_info "Using auto-suggested: $target_dir"
    else
        case $dir_choice in
            1) target_dir="global" ;;
            2) target_dir="agents/master" ;;
            3) target_dir="agents/tech" ;;
            4) target_dir="agents/data" ;;
            5) target_dir="agents/writer" ;;
            6) target_dir="agents/life" ;;
            7) target_dir="agents/finance" ;;
            *)
                log_error "Invalid choice"
                return 1
                ;;
        esac
    fi

    # 移动文件
    local target_path="$KNOWLEDGE_DIR/$target_dir"
    if [[ ! -d "$target_path" ]]; then
        log_error "Target directory not found: $target_path"
        return 1
    fi

    if mv "$PENDING_DIR/$filename" "$target_path/"; then
        log_success "Moved to $target_dir/"
    else
        log_error "Failed to move file"
        return 1
    fi

    # 更新索引
    echo ""
    log_info "Updating index..."
    cd "$SKILLS_DIR"
    ./scripts/index-rebuild.sh

    log_success "Index updated"
    echo ""
    log_success "✅ Knowledge published successfully"
}

# 添加验证标记
add_verification_mark() {
    local file="$1"
    local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    # 检查是否已有 verification 字段
    if grep -q "^verification:" "$file"; then
        # 更新现有字段
        sed -i "s/^  status:.*/  status: \"verified\"/" "$file"
        sed -i "s/^  verified_by:.*/  verified_by: \"manual\"/" "$file"
        sed -i "s/^  verified_at:.*/  verified_at: \"$timestamp\"/" "$file"
        sed -i "s/^  notes:.*/  notes: \"手动快速验证\"/" "$file"
    else
        # 添加新字段（在最后一个 --- 之前）
        sed -i "/^---$/i\\
verification:\\
  status: \"verified\"\\
  verified_by: \"manual\"\\
  verified_at: \"$timestamp\"\\
  verified_method: \"manual\"\\
  notes: \"手动快速验证\"\\
" "$file"
    fi
}

# 主菜单
show_menu() {
    echo ""
    echo -e "${BLUE}=== Quick Knowledge Verification ===${NC}"
    echo ""
    echo "Options:"
    echo "  1) List pending knowledge"
    echo "  2) Verify all pending knowledge"
    echo "  3) Verify single knowledge"
    echo "  4) Exit"
    echo ""
}

# 主函数
main() {
    check_dirs

    while true; do
        show_menu
        read -p "Select option (1-4): " choice

        case $choice in
            1)
                list_pending || true
                ;;
            2)
                verify_all
                echo ""
                read -p "Press Enter to continue..."
                ;;
            3)
                if list_pending; then
                    read -p "Enter knowledge filename: " filename
                    verify_single "$filename"
                fi
                echo ""
                read -p "Press Enter to continue..."
                ;;
            4)
                log_info "Exiting..."
                exit 0
                ;;
            *)
                log_error "Invalid option"
                ;;
        esac
    done
}

# 运行主函数
main