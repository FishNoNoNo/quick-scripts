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

# ==================== 配置时区与时间同步 ====================
set_timezone() {
    print_info "开始配置时区与时间同步..."
    
    echo ""
    echo "请选择时区："
    echo "1) Asia/Shanghai (中国标准时间，推荐)"
    echo "2) UTC"
    echo "3) 自定义"
    read -p "请选择 (1-3，默认1): " tz_choice
    
    case ${tz_choice:-1} in
        1)
            timezone="Asia/Shanghai"
            ;;
        2)
            timezone="UTC"
            ;;
        3)
            read -p "请输入时区（例如 Asia/Shanghai）: " timezone
            if [ -z "$timezone" ]; then
                print_error "时区不能为空"
                return 1
            fi
            ;;
        *)
            print_warning "无效选择，使用默认时区 Asia/Shanghai"
            timezone="Asia/Shanghai"
            ;;
    esac
    
    sudo timedatectl set-timezone "$timezone"
    check_command "设置时区失败"
    
    print_info "开启 NTP 时间同步..."
    sudo timedatectl set-ntp true
    check_command "开启 NTP 时间同步失败"
    
    print_success "时区已设置为: $timezone"
    timedatectl status
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    set_timezone
fi
