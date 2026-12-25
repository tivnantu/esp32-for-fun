# shellcheck shell=bash
#
# build.sh 与 flash.sh 共用：解析 ESP-IDF 调用命令与配置变体。

# EIM 激活脚本把 idf.py 定义成含点号的 shell 函数，无法传给子进程；
# 改用可继承的 IDF_PATH / IDF_PYTHON_ENV_PATH 拼出调用命令
# （官方 export.sh 激活后直接走 PATH 中的 idf.py）。
resolve_idf_command() {
    IDF_CMD=()
    if command -v idf.py >/dev/null 2>&1; then
        IDF_CMD=(idf.py)
    elif [[ -n "${IDF_PATH:-}" && -f "$IDF_PATH/tools/idf.py" ]]; then
        if [[ -n "${IDF_PYTHON_ENV_PATH:-}" && -x "$IDF_PYTHON_ENV_PATH/bin/python" ]]; then
            IDF_CMD=("$IDF_PYTHON_ENV_PATH/bin/python" "$IDF_PATH/tools/idf.py")
        else
            IDF_CMD=(python3 "$IDF_PATH/tools/idf.py")
        fi
    else
        echo "错误：未找到 ESP-IDF。" >&2
        echo "请先按 docs/04-build-and-flash.md 第 3 节激活 ESP-IDF。" >&2
        exit 1
    fi
}

# 映射配置变体到构建目录、sdkconfig 与 defaults 列表。
# 参数：空 | --all | --mixed
configure_variant() {
    BUILD_DIR="build"
    SDKCONFIG="sdkconfig"
    DEFAULTS="sdkconfig.defaults"
    case "${1:-}" in
    "")
        ;;
    --all)
        BUILD_DIR="build-all"
        SDKCONFIG="sdkconfig.all"
        DEFAULTS="sdkconfig.defaults;configs/all-subsystems.defaults"
        ;;
    --mixed)
        BUILD_DIR="build-mixed"
        SDKCONFIG="sdkconfig.mixed"
        DEFAULTS="sdkconfig.defaults;configs/mixed.defaults"
        ;;
    *)
        echo "错误：未知配置参数：$1" >&2
        return 2
        ;;
    esac
}
