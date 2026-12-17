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

# 单独运行本脚本时加载已安装的 pyenv
if [ -d "$HOME/.pyenv" ]; then
    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"
    eval "$(pyenv init --path 2>/dev/null)"
    eval "$(pyenv init - 2>/dev/null)"
fi

# ==================== 安装 Python（手动下载方式）====================
install_python() {
    print_info "开始安装 Python..."
    
    # 检查 pyenv 是否可用
    if ! command -v pyenv &> /dev/null; then
        print_error "pyenv 未安装，请先运行 pyenv.sh 安装 pyenv"
        return 1
    fi
    
    # 默认版本
    DEFAULT_VERSION="3.12.13"
    read -p "请输入要安装的 Python 版本（默认: $DEFAULT_VERSION）: " python_version
    python_version=${python_version:-$DEFAULT_VERSION}
    
    # 检查是否已安装该版本
    if pyenv versions | grep -q "$python_version"; then
        print_warning "Python $python_version 已安装"
        pyenv global "$python_version"
        print_success "已设置 Python $python_version 为全局版本"
        python --version
        return 0
    fi
    
    # 选择镜像源
    echo ""
    echo "请选择下载镜像源："
    echo "1) 阿里云（推荐）"
    echo "2) 清华（可能受限）"
    echo "3) 华为云"
    echo "4) 腾讯云"
    echo "5) 中科大"
    read -p "请选择 (1-5，默认1): " mirror_choice
    mirror_choice=${mirror_choice:-1}
    
    case $mirror_choice in
        1)
            MIRROR_URL="https://mirrors.aliyun.com/python/"
            print_info "使用阿里云镜像"
            ;;
        2)
            MIRROR_URL="https://mirrors.tuna.tsinghua.edu.cn/python/"
            print_info "使用清华镜像"
            ;;
        3)
            MIRROR_URL="https://mirrors.huaweicloud.com/python/"
            print_info "使用华为云镜像"
            ;;
        4)
            MIRROR_URL="https://mirrors.cloud.tencent.com/python/"
            print_info "使用腾讯云镜像"
            ;;
        5)
            MIRROR_URL="https://mirrors.ustc.edu.cn/python/"
            print_info "使用中科大镜像"
            ;;
        *)
            MIRROR_URL="https://mirrors.aliyun.com/python/"
            print_info "使用阿里云镜像（默认）"
            ;;
    esac
    
    # 1. 创建缓存目录
    print_info "创建缓存目录..."
    mkdir -p ~/.pyenv/cache
    
    # 2. 手动下载源码包到缓存
    print_info "下载 Python $python_version 源码包..."
    cd ~/.pyenv/cache
    
    if [ -f "Python-$python_version.tar.xz" ] && [ -s "Python-$python_version.tar.xz" ]; then
        print_info "源码包已存在，跳过下载"
    else
        print_info "从 $MIRROR_URL 下载..."
        wget "${MIRROR_URL}${python_version}/Python-${python_version}.tar.xz"
        
        # 如果下载失败，尝试官方源
        if [ $? -ne 0 ]; then
            print_warning "镜像下载失败，尝试官方源..."
            wget "https://www.python.org/ftp/python/${python_version}/Python-${python_version}.tar.xz"
            check_command "所有下载源均失败"
        fi
    fi
    
    # 3. 验证下载
    if [ -f "Python-$python_version.tar.xz" ] && [ -s "Python-$python_version.tar.xz" ]; then
        print_success "源码包下载成功"
        ls -lh "Python-$python_version.tar.xz"
    else
        print_error "源码包下载失败"
        return 1
    fi
    
    cd - > /dev/null
    
    # 4. 安装 Python（会跳过下载直接使用缓存）
    print_info "安装 Python $python_version..."
    pyenv install "$python_version"
    check_command "Python $python_version 安装失败"
    
    # 5. 设置为全局版本
    print_info "设置 Python $python_version 为全局版本..."
    pyenv global "$python_version"
    check_command "设置全局版本失败"
    
    # 6. 验证安装
    print_success "Python $python_version 安装成功！"
    echo "=========================================="
    echo "当前 Python 版本:"
    python --version
    echo "当前 pip 版本:"
    pip --version
    echo "=========================================="
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_python
fi
