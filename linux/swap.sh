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

# ==================== 配置 Swap ====================
configure_swap() {
    print_info "检查 Swap 配置..."
    
    SWAP_PATH="/www/swap"
    SWAP_DIR="/www"
    
    if [ ! -d "$SWAP_DIR" ]; then
        print_info "创建目录 $SWAP_DIR"
        sudo mkdir -p "$SWAP_DIR"
        check_command "创建目录 $SWAP_DIR 失败"
    fi
    
    swap_total=$(free -m | grep Swap | awk '{print $2}')
    
    if [ "$swap_total" -gt 0 ]; then
        print_info "当前已有 Swap 空间: ${swap_total}MB"
        current_swap=$(swapon --show=NAME --noheadings | head -1)
        if [ -n "$current_swap" ]; then
            print_info "当前swap文件位置: $current_swap"
        fi
        read -p "是否重新配置 Swap? (y/n): " reconfig_swap
        if [[ ! $reconfig_swap =~ ^[Yy]$ ]]; then
            return 0
        fi
    fi
    
    read -p "请输入要创建的 Swap 大小 (单位: MB, 默认: 4096): " swap_size
    swap_size=${swap_size:-4096}
    
    if [ -f "$SWAP_PATH" ]; then
        print_warning "检测到已存在的 $SWAP_PATH，正在移除..."
        sudo swapoff "$SWAP_PATH" 2>/dev/null
        sudo rm -f "$SWAP_PATH"
    fi
    
    print_info "正在创建 ${swap_size}MB 的 swap 文件到 $SWAP_PATH..."
    sudo dd if=/dev/zero of="$SWAP_PATH" bs=1M count=$swap_size status=progress
    check_command "创建 swap 文件失败"
    
    sudo chmod 600 "$SWAP_PATH"
    sudo mkswap "$SWAP_PATH"
    check_command "格式化 swap 失败"
    
    sudo swapon "$SWAP_PATH"
    check_command "启用 swap 失败"
    
    sudo sed -i '/swapfile/d' /etc/fstab
    echo "$SWAP_PATH none swap sw 0 0" | sudo tee -a /etc/fstab
    
    print_info "配置 swappiness 参数..."
    if grep -q "vm.swappiness" /etc/sysctl.conf; then
        sudo sed -i 's/vm.swappiness=.*/vm.swappiness=10/' /etc/sysctl.conf
    else
        echo "vm.swappiness=10" | sudo tee -a /etc/sysctl.conf
    fi
    sudo sysctl -p > /dev/null 2>&1
    
    print_success "Swap 配置完成！"
    echo "=========================================="
    echo "Swap 文件位置: $SWAP_PATH"
    echo "Swap 大小: ${swap_size}MB"
    echo "=========================================="
    free -h
    echo ""
    swapon --show
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    configure_swap
fi
