#!/usr/bin/env bash
#
# 构建并烧录。
#
# 用法：
#   scripts/flash.sh [--all | --mixed] [-p /dev/ttyACM0] [-b 460800]
#
# 默认端口 /dev/ttyACM0，对应 ESP32-S3 的原生 USB-Serial-JTAG。
# 该接口在本机上不会被 esptool 的自动探测列出，必须显式指定端口。
#
# 访问串口需要权限：把当前用户加入 uucp 组后重新登录即可免 sudo。
# 未生效时修正用户组权限；直接 sudo 会重置环境，需保留环境则用 sudo -E。

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
source "$ROOT/scripts/common.sh"

PORT="${ESPPORT:-/dev/ttyACM0}"
BAUD="${ESPBAUD:-460800}"
VARIANT=""

while [[ $# -gt 0 ]]; do
    case "$1" in
    --all | --mixed)
        [[ -z "$VARIANT" ]] || { echo "错误：重复的配置参数" >&2; exit 2; }
        VARIANT="$1"
        shift
        ;;
    -p)
        [[ $# -ge 2 ]] || { echo "错误：-p 缺少端口" >&2; exit 2; }
        PORT="$2"
        shift 2
        ;;
    -b)
        [[ $# -ge 2 ]] || { echo "错误：-b 缺少波特率" >&2; exit 2; }
        BAUD="$2"
        shift 2
        ;;
    *)
        echo "未知参数：$1" >&2
        exit 2
        ;;
    esac
done

resolve_idf_command
configure_variant "$VARIANT"

BUILD_ARGS=()
if [[ -n "$VARIANT" ]]; then
    BUILD_ARGS=("$VARIANT")
fi
"$ROOT/scripts/build.sh" "${BUILD_ARGS[@]}"

# 复用 build.sh 同一组 -B/-D 参数，让 idf.py 从对应配置的构建目录生成烧录参数。
# 分区、Flash 模式/大小/频率与烧录偏移由 ESP-IDF 按当前 sdkconfig 生成。
"${IDF_CMD[@]}" -B "$BUILD_DIR" -D SDKCONFIG="$SDKCONFIG" -D SDKCONFIG_DEFAULTS="$DEFAULTS" \
    -p "$PORT" -b "$BAUD" flash

echo "已烧录。串口日志："
echo "  python -m serial.tools.miniterm $PORT 115200"
