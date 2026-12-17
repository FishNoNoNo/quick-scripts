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

# ==================== 安装 MongoDB ====================
install_mongodb() {
    print_info "开始安装 MongoDB..."
    
    if command -v mongod &> /dev/null; then
        print_warning "MongoDB 已安装，跳过"
        mongod --version | head -n 1
        return 0
    fi
    
    # 检测系统版本
    if [ ! -f /etc/os-release ]; then
        print_error "无法识别系统版本"
        return 1
    fi
    . /etc/os-release
    if [ "$ID" != "ubuntu" ]; then
        print_error "此脚本仅支持 Ubuntu，当前系统: ${PRETTY_NAME:-unknown}"
        return 1
    fi
    codename="${VERSION_CODENAME:-$UBUNTU_CODENAME}"
    if [ -z "$codename" ]; then
        print_error "无法获取 Ubuntu 版本代号"
        return 1
    fi
    arch=$(dpkg --print-architecture)
    print_info "检测到系统: Ubuntu $codename ($arch)"
    
    print_info "更新 apt 源缓存并安装依赖..."
    sudo apt update
    check_command "apt update 失败"
    sudo apt install -y gnupg curl
    check_command "依赖安装失败"
    
    print_info "导入 MongoDB 8.0 官方 GPG 密钥..."
    key_tmp=$(mktemp)
    if ! curl -fsSL https://www.mongodb.org/static/pgp/server-8.0.asc -o "$key_tmp"; then
        rm -f "$key_tmp"
        print_error "下载 MongoDB GPG 密钥失败"
        return 1
    fi
    sudo gpg --dearmor --yes -o /usr/share/keyrings/mongodb-server-8.0.gpg "$key_tmp"
    gpg_result=$?
    rm -f "$key_tmp"
    if [ $gpg_result -ne 0 ]; then
        print_error "导入 MongoDB GPG 密钥失败"
        return 1
    fi
    
    print_info "添加 MongoDB 8.0 软件源..."
    echo "deb [ arch=${arch} signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu ${codename}/mongodb-org/8.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-8.0.list > /dev/null
    check_command "写入 MongoDB 软件源失败"
    
    print_info "更新 apt 源缓存..."
    sudo apt update
    check_command "apt update 失败"
    
    print_info "安装 mongodb-org..."
    sudo apt install -y mongodb-org
    check_command "MongoDB 安装失败"
    
    sudo systemctl enable mongod
    check_command "设置 MongoDB 开机自启失败"
    sudo systemctl restart mongod
    check_command "启动 MongoDB 失败"
    
    print_success "MongoDB 安装成功！"
    mongod --version | head -n 1
    if command -v mongosh &> /dev/null; then
        echo "mongosh 版本: $(mongosh --version)"
    fi
    print_info "配置文件: /etc/mongod.conf（默认仅监听 127.0.0.1）"
    print_info "服务状态: $(systemctl is-active mongod)"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_mongodb
fi
