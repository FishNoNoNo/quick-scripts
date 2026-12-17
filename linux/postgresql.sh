#!/bin/bash

# ============================================================
# 版权信息
# 版权所有 (C) 2026 杭州星群科技有限公司
# 公司网站: https://www.stargrptech.com
# ============================================================

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/common.sh" ]]; then
    source "$SCRIPT_DIR/common.sh"
elif [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/../common.sh" ]]; then
    source "$SCRIPT_DIR/../common.sh"
elif command -v curl &>/dev/null; then
    source <(curl -fsSL "https://library.stargrptech.com/scripts/linux/common.sh")
elif command -v wget &>/dev/null; then
    source <(wget -qO- "https://library.stargrptech.com/scripts/linux/common.sh")
else
    echo "错误: 未找到 curl 或 wget，且本地缺少 common.sh" >&2
    exit 1
fi

# ==================== 安装 PostgreSQL ====================
install_postgresql() {
    print_info "开始安装 PostgreSQL..."
    
    if command -v psql &> /dev/null; then
        print_warning "PostgreSQL 已安装，跳过"
        psql --version
        return 0
    fi
    
    print_info "更新 apt 源缓存..."
    sudo apt update
    check_command "apt update 失败"
    
    print_info "安装 postgresql 和 postgresql-contrib..."
    sudo apt install -y postgresql postgresql-contrib
    check_command "PostgreSQL 安装失败"
    
    sudo systemctl enable --now postgresql
    check_command "PostgreSQL 启动或开机自启失败"
    
    print_success "PostgreSQL 安装成功！"
    psql --version
    print_info "默认超级用户为 postgres，可使用 sudo -u postgres psql 进入"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_postgresql
fi
