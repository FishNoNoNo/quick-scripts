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

# ==================== 安装 Java (OpenJDK) ====================
install_java() {
    print_info "开始安装 Java (OpenJDK)..."
    
    # 选择版本
    echo ""
    echo "请选择要安装的 Java 版本："
    echo "1) OpenJDK 21 (LTS，推荐)"
    echo "2) OpenJDK 17 (LTS)"
    echo "3) OpenJDK 11 (LTS)"
    echo "4) OpenJDK 8"
    read -p "请选择 (1-4，默认1): " java_choice
    
    case ${java_choice:-1} in
        1)
            java_version="21"
            ;;
        2)
            java_version="17"
            ;;
        3)
            java_version="11"
            ;;
        4)
            java_version="8"
            ;;
        *)
            print_warning "无效选择，使用默认版本 21"
            java_version="21"
            ;;
    esac
    
    print_info "更新 apt 源缓存..."
    sudo apt update
    check_command "apt update 失败"
    
    print_info "安装 openjdk-${java_version}-jdk..."
    sudo apt install -y "openjdk-${java_version}-jdk"
    check_command "Java 安装失败"
    
    # 配置 JAVA_HOME
    JAVA_HOME="/usr/lib/jvm/java-${java_version}-openjdk-amd64"
    if [ ! -d "$JAVA_HOME" ]; then
        print_error "未找到 JAVA_HOME 目录: $JAVA_HOME"
        return 1
    fi
    
    print_info "配置 JAVA_HOME 环境变量..."
    sudo tee /etc/profile.d/java.sh > /dev/null <<EOF
export JAVA_HOME=$JAVA_HOME
export PATH=\$JAVA_HOME/bin:\$PATH
EOF
    
    export JAVA_HOME
    export PATH="$JAVA_HOME/bin:$PATH"
    
    print_success "Java ${java_version} 安装成功！"
    echo "JAVA_HOME: $JAVA_HOME"
    java -version
    javac -version
    print_info "环境变量已写入 /etc/profile.d/java.sh，重新登录后生效"
}

if [[ "${BASH_SOURCE[0]}" == "$0" || -z "${BASH_SOURCE[0]}" ]]; then
    check_root
    install_java
fi
