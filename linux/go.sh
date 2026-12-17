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

# ==================== 安装 Go ====================
install_go() {
    print_info "开始安装 Go..."
    
    # 检测 CPU 架构
    case "$(uname -m)" in
        x86_64|amd64)
            go_arch="amd64"
            ;;
        aarch64|arm64)
            go_arch="arm64"
            ;;
        armv7l|armv7)
            go_arch="armv6l"
            ;;
        *)
            print_error "不支持的 CPU 架构: $(uname -m)"
            return 1
            ;;
    esac
    
    # 查询最新稳定版本
    latest_go=""
    if command -v curl &>/dev/null; then
        latest_go=$(curl -fsSL --max-time 10 "https://go.dev/VERSION?m=text" 2>/dev/null | head -n 1 | sed 's/^go//')
    fi
    
    if [ -n "$latest_go" ]; then
        read -p "请输入 Go 版本（默认: $latest_go）: " go_version
        go_version=${go_version:-$latest_go}
    else
        read -p "请输入 Go 版本（例如 1.23.5）: " go_version
    fi
    go_version=${go_version#go}
    if [ -z "$go_version" ]; then
        print_error "Go 版本不能为空"
        return 1
    fi
    
    tarball="go${go_version}.linux-${go_arch}.tar.gz"
    mirror_url="https://mirrors.aliyun.com/golang/${tarball}"
    official_url="https://go.dev/dl/${tarball}"
    tmp_dir=$(mktemp -d)
    
    print_info "下载 ${tarball}..."
    if ! curl -fL --retry 3 --connect-timeout 15 -o "$tmp_dir/$tarball" "$mirror_url"; then
        print_warning "阿里云镜像下载失败，尝试 Go 官方源..."
        if ! curl -fL --retry 3 --connect-timeout 15 -o "$tmp_dir/$tarball" "$official_url"; then
            rm -rf "$tmp_dir"
            print_error "Go 安装包下载失败"
            return 1
        fi
    fi
    
    print_info "安装到 /usr/local/go ..."
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "$tmp_dir/$tarball"
    check_command "解压 Go 安装包失败"
    rm -rf "$tmp_dir"
    
    print_info "写入环境变量 /etc/profile.d/go.sh ..."
    sudo tee /etc/profile.d/go.sh > /dev/null <<'EOF'
export GOROOT=/usr/local/go
export GOPATH=$HOME/go
export PATH=$GOROOT/bin:$GOPATH/bin:$PATH
EOF
    check_command "写入 Go 环境变量失败"
    
    # 可选：配置国内代理
    echo ""
    read -p "是否设置 GOPROXY 为 https://goproxy.cn,direct? (y/n，默认y): " set_proxy
    if [[ ! $set_proxy =~ ^[Nn]$ ]]; then
        if ! grep -q "GOPROXY" /etc/profile.d/go.sh 2>/dev/null; then
            echo 'export GOPROXY=https://goproxy.cn,direct' | sudo tee -a /etc/profile.d/go.sh > /dev/null
        fi
        export GOPROXY="https://goproxy.cn,direct"
    fi
    
    export GOROOT=/usr/local/go
    export GOPATH="$HOME/go"
    export PATH="$GOROOT/bin:$GOPATH/bin:$PATH"
    
    print_success "Go 安装成功！"
    go version
    print_info "环境变量已写入 /etc/profile.d/go.sh，重新登录后生效"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_go
fi
