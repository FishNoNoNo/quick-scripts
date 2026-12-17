# Quick Scripts

杭州星群科技有限公司的服务器环境配置脚本集合，按平台和架构组织。

当前已实现 **Linux（Ubuntu 24.04）** 平台脚本；Windows 平台目录已预留，后续可继续添加。

## 目录结构

```text
quick-scripts/
├── README.md
├── LICENSE
├── linux/                  # Linux 平台
│   ├── index.sh            # Linux 交互式入口
│   ├── common.sh           # 公共函数库
│   ├── *.sh                # 跨架构通用脚本
│   ├── amd64/              # x86_64 专属脚本目录（同名脚本优先）
│   ├── arm64/              # ARM64 专属脚本目录
│   └── armv7/              # ARMv7 专属脚本目录
└── windows/                # Windows 平台（预留）
    └── README.md
```

## 快速开始

在线运行 Linux 交互式索引：

```bash
curl -fsSL https://raw.githubusercontent.com/FishNoNoNo/quick-scripts/main/linux/index.sh -o /tmp/startool.sh && sudo bash /tmp/startool.sh
```

或克隆本仓库后运行：

```bash
git clone https://github.com/FishNoNoNo/quick-scripts.git
cd quick-scripts
sudo bash linux/index.sh
```

启动后输入编号执行对应脚本，输入 `q` 退出。脚本会按需交互询问版本、端口、账号等信息，请按提示操作。

## 平台与架构

- 脚本按平台分类放在对应目录中，例如 `linux/`、`windows/`，后续可继续扩展其他平台。
- 当前 Linux 脚本面向 Ubuntu 24.04，大部分同时支持 x86_64 和 ARM64。需要下载二进制文件的脚本（如 Go、FRP）会在运行时自动识别 CPU 架构。
- 如果某个脚本需要按架构区分，可在 `linux/<arch>/` 下放置与 `linux/` 同名的脚本。`linux/index.sh` 会先查找 `linux/<当前架构>/<脚本名>`，不存在时再回退到 `linux/<脚本名>`。
- 架构目录名约定：
  - `amd64`：x86_64 / amd64
  - `arm64`：aarch64 / arm64
  - `armv7`：armv7l / armv7
- 当前 `linux/amd64`、`linux/arm64`、`linux/armv7` 目录仅作占位和约定，现有脚本无需拆分。
- 脚本优先加载同目录的 `common.sh`，其次加载上级目录的 `common.sh`；本地找不到时会自动从远程 `/scripts/linux/common.sh` 加载。

## Linux 脚本列表

| 脚本 | 说明 |
| --- | --- |
| [index.sh](linux/index.sh) | 交互式索引菜单；选择后执行本地或远程对应脚本，优先匹配当前架构 |
| [common.sh](linux/common.sh) | 公共函数库：颜色输出、`print_*`、`check_command`、`check_root` |
| [docker.sh](linux/docker.sh) | 安装 Docker 和 Docker Compose，配置镜像加速器 |
| [nginx.sh](linux/nginx.sh) | 安装 Nginx、启动服务并设置开机自启 |
| [pyenv.sh](linux/pyenv.sh) | 安装 pyenv，配置编译依赖和 shell 环境变量 |
| [python.sh](linux/python.sh) | 通过 pyenv 安装指定版本 Python，可选国内镜像源 |
| [php.sh](linux/php.sh) | 安装 PHP、PHP-FPM 及常用扩展，输出 Nginx 配置示例 |
| [certbot.sh](linux/certbot.sh) | 安装 Certbot，可选 Cloudflare / 阿里云 DNS 插件 |
| [swap.sh](linux/swap.sh) | 创建并启用 `/www/swap`，调整 swappiness |
| [node.sh](linux/node.sh) | 通过 NodeSource 安装 Node.js（24 / 22 / 20 / 自定义），可选 npm 淘宝镜像 |
| [pm2.sh](linux/pm2.sh) | 全局安装 PM2，可选配置开机自启并保存进程列表 |
| [git.sh](linux/git.sh) | 安装 Git，可选配置全局用户名和邮箱 |
| [java.sh](linux/java.sh) | 安装 OpenJDK 21 / 17 / 11 / 8，配置 `JAVA_HOME` |
| [go.sh](linux/go.sh) | 安装 Go，优先使用阿里云镜像，可选设置 GOPROXY |
| [redis.sh](linux/redis.sh) | 安装 Redis 并启动服务 |
| [mysql.sh](linux/mysql.sh) | 安装 MySQL，可选运行 `mysql_secure_installation` |
| [mongodb.sh](linux/mongodb.sh) | 通过官方源安装 MongoDB 8.0 |
| [postgresql.sh](linux/postgresql.sh) | 安装 PostgreSQL 和 contrib 扩展 |
| [ufw.sh](linux/ufw.sh) | 配置 UFW 防火墙，放行 SSH 和可选 HTTP/HTTPS |
| [fail2ban.sh](linux/fail2ban.sh) | 安装 Fail2Ban，并配置 SSH 登录失败防护 |
| [frp.sh](linux/frp.sh) | 安装 frp（frps / frpc 或两者），生成配置并注册 systemd 服务 |
| [timezone.sh](linux/timezone.sh) | 设置时区（默认 Asia/Shanghai）并开启 NTP 时间同步 |

## 运行要求

- **系统**：Linux 平台推荐 Ubuntu 24.04；部分脚本兼容其他 Ubuntu / Debian 版本，`mongodb.sh` 仅支持 Ubuntu。
- **权限**：需要 root 或通过 `sudo` 运行。
- **网络**：需要访问软件源，部分脚本会使用阿里云镜像、官方源或 GitHub。
- **Shell**：Linux 脚本使用 Bash。

## 单独运行脚本

脚本优先加载同目录的 `common.sh`；如果本地没有 `common.sh`，会自动从在线地址加载公共函数，因此也支持直接远程执行：

```bash
sudo bash linux/docker.sh
```

远程执行示例：

```bash
curl -fsSL https://raw.githubusercontent.com/FishNoNoNo/quick-scripts/main/linux/docker.sh | sudo bash
```

## Windows 平台

`windows/` 目录目前为预留目录，暂无脚本。后续添加 Windows 脚本时，建议使用 `windows/<arch>/` 组织架构专属脚本，并参照 Linux 平台提供交互式入口。详情见 [windows/README.md](windows/README.md)。

## 注意事项

- 脚本会修改系统配置、安装软件，部分脚本会修改防火墙、Swap、NodeSource / MongoDB 等系统级配置，请在确认后执行。
- Swap 路径固定为 `/www/swap`。
- PHP 使用发行版默认版本（Ubuntu 24.04 为 PHP 8.3）。
- 配置 UFW 或系统防火墙后，请确认 SSH 端口已放行，避免无法远程连接。
- FRP 服务端需在云安全组和系统防火墙中放行 `bindPort` 与 dashboard 端口，并记得替换默认 token 和密码。
- 主程序及部分脚本会写入 systemd 服务、`/etc/profile.d/` 等目录，请保留 root 权限操作。
- 建议先在测试环境验证，生产环境使用前做好快照和备份。

## 在线地址（GitHub Raw）

- Linux 脚本索引：<https://raw.githubusercontent.com/FishNoNoNo/quick-scripts/main/linux/index.sh>
- GitHub 仓库：<https://github.com/FishNoNoNo/quick-scripts>

## License

本项目采用 [MIT License](LICENSE) 开源。

Copyright (c) 2026 杭州星群科技有限公司
