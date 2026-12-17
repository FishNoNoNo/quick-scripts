# Windows

Windows 平台目录（预留）。

当前仓库仅包含 Linux（Ubuntu 24.04）平台的 Bash 脚本，位于 [`linux/`](../linux/)。

后续添加 Windows 平台脚本时，建议沿用相同的组织方式：

- `windows/index.ps1` 或 `windows/index.cmd`：Windows 平台交互入口（待添加）。
- `windows/<arch>/`：架构专属脚本，例如 `amd64`、`arm64`；通用脚本放在 `windows/` 根目录。
- 同名架构脚本优先于通用脚本。
