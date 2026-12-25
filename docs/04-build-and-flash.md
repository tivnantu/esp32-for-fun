# 编译与烧录

本章命令以 Linux（Arch Linux、x86_64）为基准。设备节点、串口权限组与 EIM 获取方式随平台变化，见第 2.1、7、9 节。

## 1. 版本选择依据

| 约束 | 值 |
| --- | --- |
| `esp_lcd_st77922` 2.0.2 要求 | ESP-IDF `>= 5.4` |
| `esp_lcd_st77922` 1.0.3 要求 | ESP-IDF `> 5.0.4, != 5.1.1` |
| 实测组合与厂商验证组合 | 见 [`README.md`](README.md)「实测基准」 |

文档以 ESP-IDF v6.x 大版本为基线；实测补丁版本与组件版本见 [`README.md`](README.md)「实测基准」。同大版本其它补丁预期兼容，跨大版本需重新验证。

[勘误] 厂商 `1-示例程序_Demo/ESP-IDF/3.5inch_ESP32-S3_LVGL/main/idf_component.yml` 声明 `idf: ">=5.1"`，未排除 1.0.3 明确不支持的 IDF 5.1.1，也与本仓库采用的 v6.x 基线不一致；以组件自身声明与实测版本为准。

## 2. 安装 ESP-IDF

### 2.1 官方安装器（EIM）

```bash
eim install -i v6.1.1 -t esp32s3 -n true
```

`-t esp32s3` 限定只安装该目标的工具链。`-i` 的版本号可替换为任意受支持的 v6.x 版本，v6.1.1 为实测补丁版本。不带 `-p` 时使用 EIM 默认位置：ESP-IDF 源码至 `~/.espressif/<版本>/esp-idf`（如 `~/.espressif/v6.1.1/esp-idf`），工具链至 `~/.espressif/tools`。

EIM 的获取方式按平台而定（Arch：`paru -S eim-cli`）。

### 2.2 传统方式

```bash
IDF_VERSION=v6.1.1
git clone -b "$IDF_VERSION" --recursive https://github.com/espressif/esp-idf.git ~/.espressif/"$IDF_VERSION"/esp-idf
cd ~/.espressif/"$IDF_VERSION"/esp-idf && ./install.sh esp32s3
```

## 3. 激活环境

### 3.1 EIM 安装

```bash
source ~/.espressif/tools/activate_idf_v6.1.1.sh
```

脚本名中的版本号随所装版本变化，可用 `ls ~/.espressif/tools/activate_idf_*.sh` 查看。

该脚本的 `is_sourced()` 以 `${0##*/}` 是否属于 `dash|bash|ksh|sh` 判定。`$0` 为空或为其他值时，脚本判定为「被执行」并退出。交互式终端下正常；在 `$0` 为空的非交互环境中须显式指定（脚本名按实际安装版本替换）：

```bash
bash -c '. ~/.espressif/tools/activate_idf_v6.1.1.sh && idf.py build' bash
```

### 3.2 传统方式安装

```bash
source ~/.espressif/"$IDF_VERSION"/esp-idf/export.sh
```

### 3.3 两种布局不可混用

EIM 将虚拟环境置于 `~/.espressif/tools/python/<IDF 版本>/venv`；ESP-IDF 自带的 `export.sh` 期望 `python_env/` 目录布局。在 EIM 布局下 `export.sh` 不可直接使用，须同时设置 `IDF_PYTHON_ENV_PATH`，或改用 3.1 节的激活脚本。

## 4. 工程结构

本仓库的完整示例在 `examples/demo/`：`CMakeLists.txt` 顶部设置 `EXTRA_COMPONENT_DIRS` 指向仓库根 `components/`，再 `include($ENV{IDF_PATH}/tools/cmake/project.cmake)`；组件依赖声明在 `components/bsp/idf_component.yml`。可编辑配置写 `sdkconfig.defaults` 与 `configs/`；`sdkconfig`、`build*`、`managed_components/` 是生成物并已忽略。

## 5. 编译

```bash
idf.py set-target esp32s3
idf.py build
```

`idf.py` 在 Ninja 生成器下不读 `CMAKE_BUILD_PARALLEL_LEVEL`，并行度由 `IDF_PY_BUILD_JOBS` 控制；低内存机器应显式设小（如 `IDF_PY_BUILD_JOBS=2`）。

首次 `set-target` 会解析 `idf_component.yml` 并下载组件至 `managed_components/`。`dependencies.lock` 记录组件解析结果，应纳入版本控制。

该锁文件只锁定组件（版本与 `component_hash`），**不锁定 ESP-IDF**：顶层 `idf` 条目记录解析时的 IDF 版本（`source.type` 为 `idf`），构建时被当前安装的版本覆盖；`>= 5.4` 一类的区间约束只出现在各组件条目自身的 `idf` 依赖中。复现实测数值须安装第 1 节记录的实测版本本身；同大版本的其它补丁版本可构建，但实测值不保证逐字一致，不得以「满足组件声明区间」代替。

## 6. 烧录

Type-C 口对应 ESP32-S3 的原生 USB-Serial-JTAG。

```bash
python -m esptool --chip esp32s3 -b 460800 \
  --before default_reset --after hard_reset -p /dev/ttyACM0 \
  write_flash --flash_mode dio --flash_size 16MB --flash_freq 80m \
  0x0 build/bootloader/bootloader.bin \
  0x8000 build/partition_table/partition-table.bin \
  0x10000 build/<project>.bin
```

偏移量为 IDF 默认单 factory 分区布局。`<project>` 为工程名，与应用镜像文件名一致。`--flash_mode` 取 `dio` 或 `qio` 均可启动。

等价的 IDF 命令：

```bash
idf.py -p /dev/ttyACM0 flash
```

## 7. 串口

| 项 | 值 |
| --- | --- |
| 接口类型 | USB-Serial-JTAG（芯片原生，非板载 USB 转串口芯片） |
| USB ID | `303a:1001`，Espressif USB JTAG/serial debug unit |
| 驱动 | CDC-ACM，Linux 免驱 |
| 设备节点 | `/dev/ttyACM0`（Linux） |
| 权限组 | Arch: `uucp`；Debian/Ubuntu: `dialout` |
| 波特率 | 该接口为 USB CDC，波特率设置不影响实际传输速率 |

加入权限组后需重新登录生效：

```bash
sudo usermod -aG uucp $USER
```

板载另有 1.25 mm 4P 串口座，引出 UART0（IO43 / IO44），可外接 USB 转串口模块。默认控制台在 USB-Serial-JTAG；改用 UART0 看日志须启用 UART 控制台并关闭 `CONFIG_ESP_CONSOLE_USB_SERIAL_JTAG`。

## 8. 下载模式

通常由 esptool 自动复位进入。自动进入失败时手动操作：

- 按住 BOOT（IO0），上电或短按 RESET，随后松开 BOOT
- 或：上电状态下按住 BOOT，短按 RESET，松开 RESET，随后松开 BOOT

## 9. 已知环境约束

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `source activate_idf_*.sh` 报 "should be sourced, not executed" | 见第 3 节 | 在交互终端执行，或显式指定 `bash` |
| `export.sh` 报找不到 `python_env/` 下的虚拟环境 | EIM 虚拟环境路径不同 | 使用 `activate_idf_*.sh` |
| 烧录报权限拒绝 | 当前用户不在串口权限组 | 加入 `uucp` / `dialout` 并重新登录 |
| `idf.py monitor` 无输出 | 控制台未切至 USB-Serial-JTAG | 置 `CONFIG_ESP_CONSOLE_USB_SERIAL_JTAG=y` |
| UART0 排针无输出 | 控制台默认走 USB-Serial-JTAG | 启用 UART 控制台并关闭 `CONFIG_ESP_CONSOLE_USB_SERIAL_JTAG` |
