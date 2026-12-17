#!/bin/bash

# ============================================================
# 版权所有 (C) 2026 杭州星群科技有限公司
# 公司网站: https://www.stargrptech.com
# 说明: 环境配置脚本索引（选择编号后执行对应脚本）
# ============================================================

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/common.sh" ]]; then
    source "$SCRIPT_DIR/common.sh"
elif command -v curl &>/dev/null; then
    source <(curl -fsSL "https://library.stargrptech.com/scripts/common.sh")
elif command -v wget &>/dev/null; then
    source <(wget -qO- "https://library.stargrptech.com/scripts/common.sh")
else
    echo "错误: 未找到 curl 或 wget，且本地缺少 common.sh" >&2
    exit 1
fi

BASE_URL="https://library.stargrptech.com/scripts"

# 脚本列表：显示名称|脚本文件名
SCRIPTS=(
    "Docker + Docker Compose|docker.sh"
    "Nginx|nginx.sh"
    "pyenv|pyenv.sh"
    "Python|python.sh"
    "PHP + PHP-FPM|php.sh"
    "Certbot + DNS 插件|certbot.sh"
    "Swap (/www/swap)|swap.sh"
    "Node.js|node.sh"
    "PM2|pm2.sh"
    "Git|git.sh"
    "Java (OpenJDK)|java.sh"
    "Go|go.sh"
    "Redis|redis.sh"
    "MySQL|mysql.sh"
    "MongoDB|mongodb.sh"
    "PostgreSQL|postgresql.sh"
    "UFW 防火墙|ufw.sh"
    "Fail2Ban|fail2ban.sh"
    "FRP|frp.sh"
    "时区/时间同步|timezone.sh"
)

# ==================== 显示菜单 ====================
show_menu() {
    clear 2>/dev/null || true
    echo "=========================================="
    echo -e "${GREEN}   杭州星群科技有限公司${NC}"
    echo -e "${GREEN}   Ubuntu 24.04 环境配置脚本${NC}"
    echo "=========================================="
    echo ""
    echo "请选择要执行的脚本："
    local i=1
    local item label
    for item in "${SCRIPTS[@]}"; do
        label="${item%%|*}"
        printf "%2d) %s\n" "$i" "$label"
        i=$((i + 1))
    done
    echo " q) 退出"
    echo ""
}

# ==================== 执行指定脚本 ====================
run_script() {
    local file="$1"
    local script_file="$file"
    local temp_file=""
    
    # 优先执行本地同目录脚本，否则从远程下载
    if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/$file" ]]; then
        script_file="$SCRIPT_DIR/$file"
        print_info "执行本地脚本: $script_file"
    else
        temp_file="$(mktemp)"
        print_info "下载并执行远程脚本: ${BASE_URL}/${file}"
        if command -v curl &>/dev/null; then
            curl -fsSL "${BASE_URL}/${file}" -o "$temp_file"
        elif command -v wget &>/dev/null; then
            wget -qO "$temp_file" "${BASE_URL}/${file}"
        else
            print_error "未找到 curl 或 wget，无法下载脚本"
            rm -f "$temp_file"
            return 1
        fi
        if [ $? -ne 0 ] || [ ! -s "$temp_file" ]; then
            print_error "脚本下载失败: ${BASE_URL}/${file}"
            rm -f "$temp_file"
            return 1
        fi
        script_file="$temp_file"
    fi
    
    bash "$script_file"
    local result=$?
    if [ -n "$temp_file" ]; then
        rm -f "$temp_file"
    fi
    
    if [ $result -eq 0 ]; then
        print_success "$file 执行完成"
    else
        print_warning "$file 执行失败（退出码: $result）"
    fi
    return $result
}

# ==================== 主程序 ====================
main() {
    check_root
    
    local count=${#SCRIPTS[@]}
    local exit_number=$((count + 1))
    
    while true; do
        show_menu
        if ! read -r -p "请输入选择 (1-${count}，q 退出): " choice; then
            echo ""
            print_info "输入结束，退出"
            exit 0
        fi
        choice="${choice//$'\r'/}"
        choice="${choice//[[:space:]]/}"
        
        # q 退出（兼容 0 和原序号）
        if [[ "$choice" =~ ^[Qq]$ || "$choice" == "0" || "$choice" == "$exit_number" ]]; then
            print_info "感谢使用，再见！"
            exit 0
        fi
        
        if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "$count" ]; then
            local item="${SCRIPTS[$((choice - 1))]}"
            local file="${item#*|}"
            echo ""
            run_script "$file"
        else
            print_error "无效选择，请输入 1-${count} 或 q 退出"
            sleep 2
            continue
        fi
        
        echo ""
        read -r -p "按回车键继续..." _ || exit 0
    done
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    main
fi
