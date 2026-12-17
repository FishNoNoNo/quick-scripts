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

# ==================== 安装 PHP + PHP-FPM ====================
install_php() {
    print_info "开始安装 PHP 和 PHP-FPM..."
    
    print_info "更新 apt 源缓存..."
    sudo apt update
    check_command "apt update 失败"
    
    print_info "安装 PHP 及常用扩展..."
    sudo apt install -y php php-fpm php-cli php-mysql php-curl php-gd \
        php-mbstring php-xml php-zip php-bcmath php-intl php-redis
    check_command "PHP 安装失败"
    
    php_version=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
    php_fpm_service="php${php_version}-fpm"
    
    print_info "启动 PHP-FPM (${php_fpm_service}) 并设置开机自启..."
    if systemctl list-unit-files --no-legend "${php_fpm_service}.service" | grep -q .; then
        sudo systemctl enable --now "$php_fpm_service"
    else
        sudo systemctl enable --now php-fpm
    fi
    check_command "PHP-FPM 启动失败"
    
    print_success "PHP 安装成功！"
    php -v | head -n 1
    echo "PHP-FPM 服务: $php_fpm_service"
    echo "PHP-FPM 套接字: /run/php/php${php_version}-fpm.sock"
    echo "php.ini 位置: $(php --ini | grep 'Loaded Configuration File' | cut -d: -f2- | sed 's/^ *//')"
    echo ""
    print_info "Nginx 配合示例:"
    echo "location ~ \\.php\$ {"
    echo "    include snippets/fastcgi-php.conf;"
    echo "    fastcgi_pass unix:/run/php/php${php_version}-fpm.sock;"
    echo "}"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_php
fi
