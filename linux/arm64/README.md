# linux/arm64

存放仅适用于 ARM64（aarch64）架构的专属脚本。

- 当前 Linux 脚本已做架构适配（例如 Go、FRP 会在运行时自动识别架构），因此本目录暂无专属脚本。
- 后续如需区分架构，可在本目录放置与 `linux/` 下同名的脚本（例如 `linux/arm64/go.sh`）。`linux/index.sh` 会优先执行 `linux/<当前架构>/` 下的同名脚本，不存在时回退到 `linux/` 下的通用脚本。
