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

# 生成随机 token
generate_token() {
    if command -v openssl &> /dev/null; then
        openssl rand -hex 16
    else
        head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n'
    fi
}

# ==================== 下载并安装 frp 二进制 ====================
download_frp() {
    # 查询最新版本
    latest_frp=""
    if command -v curl &> /dev/null; then
        latest_frp=$(curl -fsSL --max-time 10 "https://api.github.com/repos/fatedier/frp/releases/latest" 2>/dev/null | grep '"tag_name"' | head -n 1 | sed -E 's/.*"tag_name"[[:space:]]*:[[:space:]]*"v?([^"]+)".*/\1/')
    fi
    
    if [ -n "$latest_frp" ]; then
        read -p "请输入 frp 版本（默认: $latest_frp）: " frp_version
        frp_version=${frp_version:-$latest_frp}
    else
        read -p "请输入 frp 版本（例如 0.61.0）: " frp_version
    fi
    frp_version=${frp_version#v}
    if [ -z "$frp_version" ]; then
        print_error "frp 版本不能为空"
        return 1
    fi
    
    # 检测 CPU 架构
    case "$(uname -m)" in
        x86_64|amd64)
            frp_arch="amd64"
            ;;
        aarch64|arm64)
            frp_arch="arm64"
            ;;
        armv7l|armv7)
            frp_arch="arm"
            ;;
        *)
            print_error "不支持的 CPU 架构: $(uname -m)"
            return 1
            ;;
    esac
    
    tarball="frp_${frp_version}_linux_${frp_arch}.tar.gz"
    url="https://github.com/fatedier/frp/releases/download/v${frp_version}/${tarball}"
    tmp_dir=$(mktemp -d)
    
    print_info "下载 ${tarball}..."
    if ! curl -fL --retry 3 --connect-timeout 15 -o "$tmp_dir/$tarball" "$url"; then
        rm -rf "$tmp_dir"
        print_error "frp 下载失败，请检查网络或版本号"
        return 1
    fi
    
    print_info "解压 frp..."
    tar -xzf "$tmp_dir/$tarball" -C "$tmp_dir"
    check_command "解压 frp 失败"
    
    frp_dir="$tmp_dir/frp_${frp_version}_linux_${frp_arch}"
    if [ ! -f "$frp_dir/frps" ] || [ ! -f "$frp_dir/frpc" ]; then
        rm -rf "$tmp_dir"
        print_error "frp 压缩包内容异常"
        return 1
    fi
    
    print_info "安装 frps / frpc 到 /usr/local/bin ..."
    sudo install -m 755 "$frp_dir/frps" /usr/local/bin/frps
    check_command "安装 frps 失败"
    sudo install -m 755 "$frp_dir/frpc" /usr/local/bin/frpc
    check_command "安装 frpc 失败"
    
    sudo mkdir -p /etc/frp
    check_command "创建 /etc/frp 失败"
    rm -rf "$tmp_dir"
    
    print_success "frp 二进制安装完成：$(frps -v 2>/dev/null || true)"
}

# ==================== 配置 frps ====================
write_frps_config() {
    config="/etc/frp/frps.toml"
    
    if [ -f "$config" ]; then
        print_warning "检测到已存在的 $config"
        read -p "是否覆盖现有 frps 配置? (y/n，默认n): " overwrite_frps
        if [[ ! $overwrite_frps =~ ^[Yy]$ ]]; then
            print_info "保留现有 frps 配置"
            return 0
        fi
        backup="${config}.bak.$(date +%Y%m%d%H%M%S)"
        sudo cp "$config" "$backup"
        check_command "备份 $config 失败"
        print_info "已备份原配置到 $backup"
    fi
    
    read -p "请输入 frps bindPort (默认: 7000): " bind_port
    bind_port=${bind_port:-7000}
    
    read -p "请输入 frps dashboard 端口 (默认: 7500): " dashboard_port
    dashboard_port=${dashboard_port:-7500}
    
    read -p "请输入 dashboard 用户名 (默认: admin): " dashboard_user
    dashboard_user=${dashboard_user:-admin}
    
    read -p "请输入 dashboard 密码（留空自动生成）: " dashboard_password
    if [ -z "$dashboard_password" ]; then
        dashboard_password=$(generate_token)
        print_info "已生成 dashboard 密码: $dashboard_password"
    fi
    
    read -p "请输入 auth token（留空自动生成）: " auth_token
    if [ -z "$auth_token" ]; then
        auth_token=$(generate_token)
        print_info "已生成 auth token: $auth_token"
    fi
    
    print_info "写入 frps 配置 $config ..."
    sudo tee "$config" > /dev/null <<EOF
bindPort = $bind_port
auth.method = "token"
auth.token = "$auth_token"

webServer.addr = "0.0.0.0"
webServer.port = $dashboard_port
webServer.user = "$dashboard_user"
webServer.password = "$dashboard_password"
EOF
    check_command "写入 $config 失败"
    
    print_success "frps 配置已写入 $config"
    print_info "请记得在防火墙放行 ${bind_port}/tcp 和 ${dashboard_port}/tcp"
}

# ==================== 配置 frpc ====================
write_frpc_config() {
    config="/etc/frp/frpc.toml"
    
    if [ -f "$config" ]; then
        print_warning "检测到已存在的 $config"
        read -p "是否覆盖现有 frpc 配置? (y/n，默认n): " overwrite_frpc
        if [[ ! $overwrite_frpc =~ ^[Yy]$ ]]; then
            print_info "保留现有 frpc 配置"
            return 0
        fi
        backup="${config}.bak.$(date +%Y%m%d%H%M%S)"
        sudo cp "$config" "$backup"
        check_command "备份 $config 失败"
        print_info "已备份原配置到 $backup"
    fi
    
    read -p "请输入 frps 服务器地址: " server_addr
    if [ -z "$server_addr" ]; then
        print_error "frps 服务器地址不能为空"
        return 1
    fi
    
    read -p "请输入 frps 端口 (默认: 7000): " server_port
    server_port=${server_port:-7000}
    
    read -p "请输入 auth token: " auth_token
    if [ -z "$auth_token" ]; then
        print_error "auth token 不能为空"
        return 1
    fi
    
    print_info "写入 frpc 配置 $config ..."
    sudo tee "$config" > /dev/null <<EOF
serverAddr = "$server_addr"
serverPort = $server_port
auth.method = "token"
auth.token = "$auth_token"

# 示例：将本机 22 端口映射到 frps 的 6000 端口
# [[proxies]]
# name = "ssh"
# type = "tcp"
# localIP = "127.0.0.1"
# localPort = 22
# remotePort = 6000
EOF
    check_command "写入 $config 失败"
    
    print_success "frpc 配置已写入 $config"
    print_info "请编辑 $config 添加 [[proxies]] 映射后执行: sudo systemctl restart frpc"
}

# ==================== 安装 frps systemd 服务 ====================
install_frps_service() {
    print_info "配置 frps systemd 服务..."
    sudo tee /etc/systemd/system/frps.service > /dev/null <<'EOF'
[Unit]
Description=frp server
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/frps -c /etc/frp/frps.toml
Restart=on-failure
RestartSec=5s
LimitNOFILE=1048576

[Install]
WantedBy=multi-user.target
EOF
    check_command "写入 frps.service 失败"
    
    sudo systemctl daemon-reload
    sudo systemctl enable frps
    check_command "设置 frps 开机自启失败"
    sudo systemctl restart frps
    check_command "启动 frps 失败"
    
    print_success "frps 已启动并设置开机自启"
    print_info "frps 状态: $(systemctl is-active frps)"
}

# ==================== 安装 frpc systemd 服务 ====================
install_frpc_service() {
    print_info "配置 frpc systemd 服务..."
    sudo tee /etc/systemd/system/frpc.service > /dev/null <<'EOF'
[Unit]
Description=frp client
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/frpc -c /etc/frp/frpc.toml
Restart=on-failure
RestartSec=5s
LimitNOFILE=1048576

[Install]
WantedBy=multi-user.target
EOF
    check_command "写入 frpc.service 失败"
    
    sudo systemctl daemon-reload
    sudo systemctl enable frpc
    check_command "设置 frpc 开机自启失败"
    sudo systemctl restart frpc
    check_command "启动 frpc 失败"
    
    print_success "frpc 已启动并设置开机自启"
    print_info "frpc 状态: $(systemctl is-active frpc)"
}

# ==================== 安装并配置 frp ====================
install_frp() {
    print_info "开始安装 frp..."
    
    print_info "更新 apt 源缓存并安装依赖..."
    sudo apt update
    check_command "apt update 失败"
    sudo apt install -y curl tar
    check_command "依赖安装失败"
    
    download_frp || return 1
    
    echo ""
    echo "请选择要安装的 frp 角色："
    echo "1) 仅服务端 frps"
    echo "2) 仅客户端 frpc"
    echo "3) 两者都安装"
    read -p "请选择 (1-3，默认1): " role
    role=${role:-1}
    
    case $role in
        1)
            write_frps_config || return 1
            install_frps_service
            ;;
        2)
            write_frpc_config || return 1
            install_frpc_service
            ;;
        3)
            write_frps_config || return 1
            write_frpc_config || return 1
            install_frps_service
            install_frpc_service
            ;;
        *)
            print_error "无效选择"
            return 1
            ;;
    esac
    
    print_success "frp 安装配置完成！"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_frp
fi
