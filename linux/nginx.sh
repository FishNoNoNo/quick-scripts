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

# ==================== 安装 Nginx ====================
install_nginx() {
    print_info "开始安装 Nginx..."
    
    if command -v nginx &> /dev/null; then
        print_warning "Nginx 已安装，跳过"
        nginx -v
        return 0
    fi
    
    sudo apt update
    sudo apt install nginx -y
    check_command "Nginx 安装失败"
    
    sudo systemctl start nginx
    sudo systemctl enable nginx
    
    if systemctl is-active --quiet nginx; then
        print_success "Nginx 安装成功并已启动！"
        nginx -v
    else
        print_error "Nginx 启动失败"
        return 1
    fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_nginx
fi
