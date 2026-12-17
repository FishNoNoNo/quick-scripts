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

# ==================== 配置 UFW 防火墙 ====================
configure_ufw() {
    print_info "开始配置 UFW 防火墙..."
    
    if ! command -v ufw &> /dev/null; then
        print_info "更新 apt 源缓存..."
        sudo apt update
        check_command "apt update 失败"
        
        print_info "安装 ufw..."
        sudo apt install -y ufw
        check_command "UFW 安装失败"
    fi
    
    # 先放行 SSH，避免启用防火墙后无法远程连接
    read -p "请输入 SSH 端口 (默认: 22): " ssh_port
    ssh_port=${ssh_port:-22}
    print_info "放行 SSH (${ssh_port}/tcp)..."
    sudo ufw allow "${ssh_port}/tcp"
    check_command "放行 SSH 端口失败"
    
    echo ""
    read -p "是否放行 HTTP/HTTPS (80/443)? (y/n，默认y): " allow_web
    if [[ ! $allow_web =~ ^[Nn]$ ]]; then
        sudo ufw allow 80/tcp
        check_command "放行 80 端口失败"
        sudo ufw allow 443/tcp
        check_command "放行 443 端口失败"
        print_info "已放行 80/443 端口"
    fi
    
    print_info "启用 UFW 防火墙..."
    sudo ufw --force enable
    check_command "启用 UFW 失败"
    
    print_success "UFW 防火墙配置完成！"
    sudo ufw status verbose
    print_warning "请确认 SSH 端口 ${ssh_port} 已放行，避免无法远程连接"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    configure_ufw
fi
