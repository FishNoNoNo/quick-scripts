# linux/armv7

存放仅适用于 ARMv7（armv7l/armv7）架构的专属脚本。

- 当前 Linux 脚本已做架构适配，因此本目录暂无专属脚本。
- 后续如需区分架构，可在本目录放置与 `linux/` 下同名的脚本。`linux/index.sh` 会优先执行 `linux/<当前架构>/` 下的同名脚本，不存在时回退到 `linux/` 下的通用脚本。
