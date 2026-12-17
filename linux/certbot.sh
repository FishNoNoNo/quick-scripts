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

# ==================== 安装 Certbot ====================
install_certbot_core() {
    print_info "开始安装 Certbot..."
    
    if command -v certbot &> /dev/null; then
        print_warning "Certbot 已安装，跳过"
        certbot --version
        return 0
    fi
    
    # 检查是否使用 pyenv 的 Python
    if command -v pyenv &> /dev/null && pyenv version | grep -q "Python"; then
        print_info "使用 pyenv 管理 Python，将使用 pip 安装 certbot..."
        
        # 确保 pip 是最新的
        pip install --upgrade pip
        
        # 安装 certbot
        pip install certbot certbot-nginx
        check_command "Certbot 安装失败"
        
        # 创建软链接到系统路径
        PYTHON_BIN=$(pyenv which python)
        PYTHON_DIR=$(dirname "$PYTHON_BIN")
        sudo ln -sf "$PYTHON_DIR/certbot" /usr/local/bin/certbot 2>/dev/null || \
        sudo ln -sf "$PYTHON_BIN" /usr/local/bin/certbot 2>/dev/null
        
        print_success "Certbot 安装成功！"
        certbot --version
    else
        # 使用系统 Python 安装
        sudo apt update
        sudo apt install certbot python3-certbot-nginx -y
        check_command "Certbot 安装失败"
        print_success "Certbot 安装成功！"
        certbot --version
    fi
}

# ==================== 安装 DNS 插件 ====================
install_dns_plugins() {
    print_info "开始安装 DNS 插件..."
    
    # 询问是否安装DNS插件
    echo ""
    echo "请选择要安装的DNS插件："
    echo "1) Cloudflare (certbot-dns-cloudflare)"
    echo "2) 阿里云 (certbot-dns-aliyun)"
    echo "3) 两者都安装"
    echo "4) 不安装"
    read -p "请选择 (1-4): " dns_choice
    
    case $dns_choice in
        1)
            print_info "安装 Cloudflare DNS 插件..."
            if command -v pip &> /dev/null; then
                pip install certbot-dns-cloudflare
            else
                sudo apt install python3-certbot-dns-cloudflare -y
            fi
            check_command "Cloudflare DNS插件安装失败"
            print_success "Cloudflare DNS插件安装完成"
            echo "使用示例:"
            echo "sudo certbot certonly --dns-cloudflare --dns-cloudflare-credentials /etc/letsencrypt/cloudflare.ini -d '*.example.com'"
            ;;
        2)
            print_info "安装 阿里云 DNS 插件..."
            if command -v pip &> /dev/null; then
                pip install certbot-dns-aliyun
            else
                print_warning "pip 未找到，尝试使用系统包管理器..."
                sudo apt install python3-certbot-dns-aliyun -y 2>/dev/null || \
                print_error "无法安装阿里云DNS插件，请确保 pip 可用"
            fi
            check_command "阿里云DNS插件安装失败"
            print_success "阿里云DNS插件安装完成"
            echo "使用示例:"
            echo "sudo certbot certonly --dns-aliyun --dns-aliyun-credentials /etc/letsencrypt/aliyun.ini -d '*.example.com'"
            ;;
        3)
            print_info "安装所有 DNS 插件..."
            if command -v pip &> /dev/null; then
                pip install certbot-dns-cloudflare certbot-dns-aliyun
            else
                sudo apt install python3-certbot-dns-cloudflare -y
                sudo apt install python3-certbot-dns-aliyun -y 2>/dev/null
            fi
            print_success "所有DNS插件安装完成"
            ;;
        4)
            print_info "跳过DNS插件安装"
            ;;
        *)
            print_warning "无效选择，跳过DNS插件安装"
            ;;
    esac
}

# ==================== 安装 Certbot（包含主程序和DNS插件）====================
install_certbot() {
    install_certbot_core
    echo ""
    install_dns_plugins
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_certbot
fi
