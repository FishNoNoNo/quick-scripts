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

# ==================== 安装 Docker ====================
install_docker() {
    print_info "开始安装 Docker..."
    
    if command -v docker &> /dev/null; then
        print_warning "Docker 已安装，跳过"
        docker --version
        return 0
    fi
    
    curl -fsSL https://get.docker.com | bash -s docker --mirror Aliyun
    check_command "Docker 安装失败"

    print_info "更新 apt 源缓存..."
    apt update
    check_command "apt update 失败"
    
    print_info "配置 Docker 镜像加速器..."
    sudo mkdir -p /etc/docker
    sudo tee /etc/docker/daemon.json <<-'EOF'
{
    "registry-mirrors": [
        "https://dockerproxy.com",
        "https://docker.m.daocloud.io",
        "https://cr.console.aliyun.com",
        "https://ccr.ccs.tencentyun.com",
        "https://hub-mirror.c.163.com",
        "https://docker.nju.edu.cn",
        "https://docker.mirrors.sjtug.sjtu.edu.cn",
        "https://registry.docker-cn.com"
    ],
    "features": {
	   "containerd-snapshotter": false
    }
}
EOF
    
    sudo systemctl daemon-reload
    sudo systemctl restart docker
    sudo systemctl enable docker
    
    print_success "Docker 安装成功！"
    docker --version
    
    # 安装 Docker Compose
    print_info "安装 Docker Compose..."
    if command -v docker compose &> /dev/null; then
        print_warning "Docker Compose 插件已安装"
    else
        # 现在源已经更新，可以正常安装插件
        sudo apt install docker-compose-plugin -y
        check_command "Docker Compose 安装失败"
        print_success "Docker Compose 安装成功！"
        docker compose version
    fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_docker
fi
