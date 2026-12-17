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

# ==================== 安装 Node.js ====================
install_node() {
    print_info "开始安装 Node.js..."
    
    # 已安装时询问是否重新安装
    if command -v node &> /dev/null; then
        print_warning "Node.js 已安装：$(node -v)"
        read -p "是否重新安装? (y/n): " reinstall_node
        if [[ ! $reinstall_node =~ ^[Yy]$ ]]; then
            return 0
        fi
    fi
    
    # 选择版本
    echo ""
    echo "请选择 Node.js 版本："
    echo "1) Node.js 24 (LTS，推荐)"
    echo "2) Node.js 22 (LTS)"
    echo "3) Node.js 20 (LTS)"
    echo "4) 自定义主版本号"
    read -p "请选择 (1-4，默认1): " node_choice
    node_choice=${node_choice:-1}
    
    case $node_choice in
        1)
            node_version="24"
            ;;
        2)
            node_version="22"
            ;;
        3)
            node_version="20"
            ;;
        4)
            read -p "请输入 Node.js 主版本号（例如 24）: " node_version
            if [[ ! $node_version =~ ^[0-9]+$ ]]; then
                print_error "版本号无效"
                return 1
            fi
            ;;
        *)
            print_warning "无效选择，使用默认版本 24"
            node_version="24"
            ;;
    esac
    
    print_info "更新 apt 源缓存..."
    sudo apt update
    check_command "apt update 失败"
    
    print_info "安装 NodeSource 依赖..."
    sudo apt install -y ca-certificates curl gnupg
    check_command "依赖安装失败"
    
    # 下载 NodeSource 安装脚本
    print_info "配置 NodeSource APT 源 (Node.js ${node_version}.x)..."
    local setup_script
    setup_script=$(mktemp)
    if ! curl -fsSL "https://deb.nodesource.com/setup_${node_version}.x" -o "$setup_script"; then
        rm -f "$setup_script"
        print_error "下载 NodeSource 安装脚本失败"
        return 1
    fi
    sudo bash "$setup_script"
    local setup_result=$?
    rm -f "$setup_script"
    if [ $setup_result -ne 0 ]; then
        print_error "添加 NodeSource 源失败"
        return 1
    fi
    
    print_info "安装 Node.js..."
    sudo apt install -y nodejs
    check_command "Node.js 安装失败"
    
    print_success "Node.js 安装成功！"
    echo "Node.js 版本: $(node -v)"
    echo "npm 版本: $(npm -v)"
    
    # 可选：设置 npm 镜像源
    echo ""
    read -p "是否将 npm 镜像源设置为淘宝镜像 (https://registry.npmmirror.com)? (y/n，默认n): " set_mirror
    if [[ $set_mirror =~ ^[Yy]$ ]]; then
        npm config set registry https://registry.npmmirror.com
        check_command "npm 镜像源设置失败"
        print_success "npm 镜像源已设置：$(npm config get registry)"
    fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_node
fi
