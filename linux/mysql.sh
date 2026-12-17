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

# ==================== 安装 MySQL ====================
install_mysql() {
    print_info "开始安装 MySQL..."
    
    if command -v mysql &> /dev/null; then
        print_warning "MySQL 已安装，跳过"
        mysql --version
        return 0
    fi
    
    print_info "更新 apt 源缓存..."
    sudo apt update
    check_command "apt update 失败"
    
    print_info "安装 mysql-server..."
    sudo apt install -y mysql-server
    check_command "MySQL 安装失败"
    
    sudo systemctl enable --now mysql
    check_command "MySQL 启动或开机自启失败"
    
    print_success "MySQL 安装成功！"
    mysql --version
    
    # 可选：运行安全初始化
    echo ""
    read -p "是否运行 mysql_secure_installation 进行安全配置? (y/n，默认n): " secure
    if [[ $secure =~ ^[Yy]$ ]]; then
        sudo mysql_secure_installation
    fi
    
    print_info "MySQL root 用户可通过 sudo mysql 免密登录"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_mysql
fi
