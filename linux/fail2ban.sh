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

# ==================== 安装并配置 Fail2Ban ====================
install_fail2ban() {
    print_info "开始安装 Fail2Ban..."
    
    print_info "更新 apt 源缓存..."
    sudo apt update
    check_command "apt update 失败"
    
    print_info "安装 fail2ban 和 python3-systemd..."
    sudo apt install -y fail2ban python3-systemd
    check_command "Fail2Ban 安装失败"
    
    # 询问 SSH 端口（用于匹配 SSH 登录失败日志）
    read -p "请输入 SSH 端口 (默认: 22): " ssh_port
    ssh_port=${ssh_port:-22}
    
    JAIL_FILE="/etc/fail2ban/jail.local"
    WRITE_CONFIG=1
    if [ -f "$JAIL_FILE" ]; then
        print_warning "检测到已存在的 $JAIL_FILE"
        read -p "是否覆盖现有配置? (y/n，默认n): " overwrite_jail
        if [[ ! $overwrite_jail =~ ^[Yy]$ ]]; then
            WRITE_CONFIG=0
        else
            backup_file="${JAIL_FILE}.bak.$(date +%Y%m%d%H%M%S)"
            sudo cp "$JAIL_FILE" "$backup_file"
            check_command "备份 $JAIL_FILE 失败"
            print_info "已备份原配置到 $backup_file"
        fi
    fi
    
    if [ "$WRITE_CONFIG" -eq 1 ]; then
        print_info "写入 Fail2Ban 配置 $JAIL_FILE (SSH 端口: $ssh_port)..."
        sudo tee "$JAIL_FILE" > /dev/null <<EOF
[DEFAULT]
bantime = 1h
findtime = 10m
maxretry = 5
ignoreip = 127.0.0.1/8 ::1
backend = systemd

[sshd]
enabled = true
port = $ssh_port
filter = sshd
backend = systemd
maxretry = 5
EOF
    fi
    
    print_info "启动并设置 Fail2Ban 开机自启..."
    sudo systemctl enable fail2ban
    check_command "设置 Fail2Ban 开机自启失败"
    sudo systemctl restart fail2ban
    check_command "启动 Fail2Ban 失败"
    
    print_success "Fail2Ban 安装配置完成！"
    echo "配置文件: $JAIL_FILE"
    sudo fail2ban-client status
    echo ""
    print_info "sshd 防护状态:"
    sudo fail2ban-client status sshd
    print_warning "如 SSH 端口不是 ${ssh_port}，请修改 $JAIL_FILE 中的 port 后执行: sudo systemctl restart fail2ban"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_fail2ban
fi
