# Quick Scripts

杭州星群科技有限公司 **Ubuntu 24.04 服务器环境配置脚本集合**。

所有脚本可通过交互式索引 [index.sh](index.sh) 选择执行，覆盖常见的服务器软件安装、服务初始化、安全加固与基础配置。

## 快速开始

在线运行交互式索引：

```bash
curl -fsSL https://library.stargrptech.com/scripts/index.sh -o /tmp/startool.sh && sudo bash /tmp/startool.sh
```

或克隆本仓库后运行：

```bash
git clone https://github.com/FishNoNoNo/quick-scripts.git
cd quick-scripts
sudo bash index.sh
```

启动后输入编号执行对应脚本，输入 `q` 退出。脚本会按需交互询问版本、端口、账号等信息，请按提示操作。

## 脚本列表

| 脚本 | 说明 |
| --- | --- |
| [index.sh](index.sh) | 交互式索引菜单；选择后执行本地或远程对应脚本 |
| [common.sh](common.sh) | 公共函数库：颜色输出、`print_*`、`check_command`、`check_root` |
| [docker.sh](docker.sh) | 安装 Docker 和 Docker Compose，配置镜像加速器 |
| [nginx.sh](nginx.sh) | 安装 Nginx、启动服务并设置开机自启 |
| [pyenv.sh](pyenv.sh) | 安装 pyenv，配置编译依赖和 shell 环境变量 |
| [python.sh](python.sh) | 通过 pyenv 安装指定版本 Python，可选国内镜像源 |
| [php.sh](php.sh) | 安装 PHP、PHP-FPM 及常用扩展，输出 Nginx 配置示例 |
| [certbot.sh](certbot.sh) | 安装 Certbot，可选 Cloudflare / 阿里云 DNS 插件 |
| [swap.sh](swap.sh) | 创建并启用 `/www/swap`，调整 swappiness |
| [node.sh](node.sh) | 通过 NodeSource 安装 Node.js（24 / 22 / 20 / 自定义），可选 npm 淘宝镜像 |
| [pm2.sh](pm2.sh) | 全局安装 PM2，可选配置开机自启并保存进程列表 |
| [git.sh](git.sh) | 安装 Git，可选配置全局用户名和邮箱 |
| [java.sh](java.sh) | 安装 OpenJDK 21 / 17 / 11 / 8，配置 `JAVA_HOME` |
| [go.sh](go.sh) | 安装 Go，优先使用阿里云镜像，可选设置 GOPROXY |
| [redis.sh](redis.sh) | 安装 Redis 并启动服务 |
| [mysql.sh](mysql.sh) | 安装 MySQL，可选运行 `mysql_secure_installation` |
| [mongodb.sh](mongodb.sh) | 通过官方源安装 MongoDB 8.0 |
| [postgresql.sh](postgresql.sh) | 安装 PostgreSQL 和 contrib 扩展 |
| [ufw.sh](ufw.sh) | 配置 UFW 防火墙，放行 SSH 和可选 HTTP/HTTPS |
| [fail2ban.sh](fail2ban.sh) | 安装 Fail2Ban，并配置 SSH 登录失败防护 |
| [frp.sh](frp.sh) | 安装 frp（frps / frpc 或两者），生成配置并注册 systemd 服务 |
| [timezone.sh](timezone.sh) | 设置时区（默认 Asia/Shanghai）并开启 NTP 时间同步 |

## 运行要求

- **系统**：推荐 Ubuntu 24.04；部分脚本兼容其他 Ubuntu / Debian 版本，`mongodb.sh` 仅支持 Ubuntu。
- **权限**：需要 root 或通过 `sudo` 运行。
- **网络**：需要访问软件源，部分脚本会使用阿里云镜像、官方源或 GitHub。
- **Shell**：使用 Bash。

## 单独运行脚本

脚本优先加载同目录下的 `common.sh`；如果本地没有 `common.sh`，会自动从在线地址加载公共函数，因此也支持直接远程执行：

```bash
sudo bash docker.sh
```

远程执行示例：

```bash
curl -fsSL https://library.stargrptech.com/scripts/docker.sh | sudo bash
```

## 注意事项

- 脚本会修改系统配置、安装软件，部分脚本会修改防火墙、Swap、NodeSource / MongoDB 等系统级配置，请在确认后执行。
- Swap 路径固定为 `/www/swap`。
- PHP 使用发行版默认版本（Ubuntu 24.04 为 PHP 8.3）。
- 配置 UFW 或系统防火墙后，请确认 SSH 端口已放行，避免无法远程连接。
- FRP 服务端需在云安全组和系统防火墙中放行 `bindPort` 与 dashboard 端口，并记得替换默认 token 和密码。
- 主程序及部分脚本会写入 systemd 服务、`/etc/profile.d/` 等目录，请保留 root 权限操作。
- 建议先在测试环境验证，生产环境使用前做好快照和备份。

## 在线地址

- 脚本索引：<https://library.stargrptech.com/scripts/index.sh>
- GitHub 仓库：<https://github.com/FishNoNoNo/quick-scripts>

## License

本项目采用 [MIT License](LICENSE) 开源。

Copyright (c) 2026 杭州星群科技有限公司
