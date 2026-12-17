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

# ==================== 安装 Git ====================
install_git() {
    print_info "开始安装 Git..."
    
    if command -v git &> /dev/null; then
        print_warning "Git 已安装，版本：$(git --version)"
    else
        sudo apt update
        check_command "apt update 失败"
        sudo apt install -y git
        check_command "Git 安装失败"
        print_success "Git 安装成功！"
    fi
    
    echo "Git 版本：$(git --version)"
    
    # 可选：配置全局用户信息
    echo ""
    read -p "是否配置 Git 全局 user.name / user.email? (y/n，默认n): " config_git
    if [[ $config_git =~ ^[Yy]$ ]]; then
        read -p "请输入 user.name: " git_name
        read -p "请输入 user.email: " git_email
        if [ -n "$git_name" ]; then
            git config --global user.name "$git_name"
        fi
        if [ -n "$git_email" ]; then
            git config --global user.email "$git_email"
        fi
        print_success "Git 全局用户信息配置完成"
        git config --global --list
    fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_git
fi
