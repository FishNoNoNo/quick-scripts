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

# ==================== 安装 pyenv ====================
install_pyenv() {
    print_info "开始安装 pyenv..."
    
    # 检查是否已安装且可用
    if [ -d "$HOME/.pyenv" ] && command -v pyenv &> /dev/null; then
        print_success "pyenv 已安装且可用"
        pyenv --version
        read -p "是否重新安装? (y/n): " reinstall
        if [[ ! $reinstall =~ ^[Yy]$ ]]; then
            return 0
        fi
    fi
    
    # 如果目录存在，清理
    if [ -d "$HOME/.pyenv" ]; then
        print_warning "清理旧的 pyenv 目录..."
        rm -rf "$HOME/.pyenv"
        print_info "清理完成"
    fi
    
    # 安装编译依赖
    print_info "安装编译依赖..."
    sudo apt update
    sudo apt install -y make build-essential libssl-dev zlib1g-dev \
        libbz2-dev libreadline-dev libsqlite3-dev wget curl llvm \
        libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev \
        liblzma-dev git
    check_command "依赖安装失败"
    
    # 从 GitHub 克隆 pyenv（如果 GitHub 慢，可换清华镜像）
    print_info "从 GitHub 克隆 pyenv..."
    git clone https://github.com/pyenv/pyenv.git ~/.pyenv
    # 如果上面的命令失败，尝试使用清华镜像
    if [ $? -ne 0 ]; then
        print_warning "GitHub 克隆失败，尝试使用清华镜像..."
        git clone https://mirrors.tuna.tsinghua.edu.cn/git/pyenv.git ~/.pyenv
        check_command "pyenv 克隆失败"
    fi
    
    # 编译动态扩展（可选，提升性能）
    print_info "编译 pyenv 动态扩展..."
    cd ~/.pyenv && src/configure && make -C src
    cd - > /dev/null
    
    # 配置 pyenv 环境变量
    print_info "配置 pyenv 环境变量..."
    
    # 检测 shell 类型
    SHELL_TYPE=$(basename "$SHELL")
    RC_FILE=""
    
    case $SHELL_TYPE in
        bash)
            RC_FILE="$HOME/.bashrc"
            ;;
        zsh)
            RC_FILE="$HOME/.zshrc"
            ;;
        *)
            RC_FILE="$HOME/.bashrc"
            ;;
    esac
    
    # 添加 pyenv 配置到 rc 文件（如果尚未添加）
    if ! grep -q "PYENV_ROOT" "$RC_FILE" 2>/dev/null; then
        cat >> "$RC_FILE" << 'EOF'

# pyenv 配置
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init --path)"
eval "$(pyenv init -)"
EOF
        print_info "已添加 pyenv 配置到 $RC_FILE"
    fi
    
    # 导出环境变量供当前会话使用
    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"
    eval "$(pyenv init --path)" 2>/dev/null
    eval "$(pyenv init -)" 2>/dev/null
    
    # 重新加载配置文件
    if [ -f "$RC_FILE" ]; then
        source "$RC_FILE" 2>/dev/null || true
    fi
    
    # 验证安装
    if command -v pyenv &> /dev/null; then
        print_success "pyenv 安装成功！"
        pyenv --version
        return 0
    else
        print_error "pyenv 安装失败"
        return 1
    fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_pyenv
fi
