#!/usr/bin/env bash
#
# 构建。
#
# 用法：
#   scripts/build.sh            构建出厂配置（全部可选子系统关闭）
#   scripts/build.sh --all      构建打开了全部可选子系统的配置
#   scripts/build.sh --mixed    构建混合配置（touch 与 sdcard 单独开启）
#
# 三套配置的用途：
#   --all 与出厂配置覆盖门控的两个角，保证被关闭的代码始终可编译；
#   --mixed 让复合门控条件各由单侧开启满足，覆盖两个角之间的组合。

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
source "$ROOT/scripts/common.sh"

resolve_idf_command

# idf.py 在 Ninja 生成器下只认 IDF_PY_BUILD_JOBS（CMAKE_BUILD_PARALLEL_LEVEL 只影响
# 宿主侧 cmake --build）。默认限 2 个并行任务，避免 8 GB 机器被默认并行拖卡；
# 需要更多并行时显式设置 IDF_PY_BUILD_JOBS。
export IDF_PY_BUILD_JOBS="${IDF_PY_BUILD_JOBS:-2}"

VARIANT=""
case "${1:-}" in
--all | --mixed)
    VARIANT="$1"
    shift
    ;;
esac
configure_variant "$VARIANT"

exec "${IDF_CMD[@]}" -B "$BUILD_DIR" -D SDKCONFIG="$SDKCONFIG" -D SDKCONFIG_DEFAULTS="$DEFAULTS" build "$@"
