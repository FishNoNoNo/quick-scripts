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

# ==================== 安装 Redis ====================
install_redis() {
    print_info "开始安装 Redis..."
    
    if command -v redis-server &> /dev/null; then
        print_warning "Redis 已安装，版本：$(redis-server --version)"
        redis-cli ping 2>/dev/null || true
        return 0
    fi
    
    print_info "更新 apt 源缓存..."
    sudo apt update
    check_command "apt update 失败"
    
    print_info "安装 redis-server..."
    sudo apt install -y redis-server
    check_command "Redis 安装失败"
    
    sudo systemctl enable --now redis-server
    check_command "Redis 启动或开机自启失败"
    
    print_success "Redis 安装成功！"
    redis-server --version
    redis-cli ping
    print_info "配置文件: /etc/redis/redis.conf"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_redis
fi
