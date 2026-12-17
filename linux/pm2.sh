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

# ==================== 安装 PM2 ====================
install_pm2() {
    print_info "开始安装 PM2..."
    
    # 检查 Node.js / npm
    if ! command -v node &> /dev/null || ! command -v npm &> /dev/null; then
        print_error "未检测到 Node.js/npm，请先运行 node.sh 安装 Node.js"
        return 1
    fi
    print_info "当前 Node.js 版本: $(node -v)"
    
    if command -v pm2 &> /dev/null; then
        print_warning "PM2 已安装，跳过安装"
        pm2 -v
    else
        print_info "全局安装 PM2..."
        if [[ $EUID -ne 0 ]]; then
            sudo npm install -g pm2
        else
            npm install -g pm2
        fi
        check_command "PM2 安装失败"
        print_success "PM2 安装成功！"
        echo "PM2 版本: $(pm2 -v)"
    fi
    
    # 可选：配置开机自启
    echo ""
    read -p "是否配置 PM2 开机自启? (y/n，默认n): " auto_start
    if [[ $auto_start =~ ^[Yy]$ ]]; then
        print_info "配置 PM2 开机自启..."
        if [[ $EUID -eq 0 ]]; then
            pm2 startup systemd -u root --hp /root
        else
            sudo env "PATH=$PATH" pm2 startup systemd -u "$USER" --hp "$HOME"
        fi
        check_command "PM2 开机自启配置失败"
        pm2 save
        check_command "PM2 进程列表保存失败"
        print_success "PM2 开机自启配置完成！"
    fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    install_pm2
fi
