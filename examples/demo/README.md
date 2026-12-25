# examples/demo

LCDWiki ES3C35P 的完整演示工程：12 个场景覆盖显示、背光、按键、触摸、RGB 指示灯、音频、电池检测与 MicroSD。硬件、引脚与实测记录见 [`../../docs/README.md`](../../docs/README.md)。

## 一、目录与依赖

本示例位于 `examples/demo/`；共享组件在仓库根 `components/`：

```text
examples/demo/
  CMakeLists.txt        设置 EXTRA_COMPONENT_DIRS 指向仓库根 components/
  sdkconfig.defaults    默认配置（可选子系统全关）
  configs/              全开与混合配置变体
  main/                 app.c（横带渲染与场景调度）、scenes.h、scenes/
  scripts/              build / flash / check / host-tests
  tools/preview/        宿主侧场景渲染校验
components/bsp/         板级支持：引脚、QSPI 显示、背光、按键、I2C、触摸、音频、RGB、电池、MicroSD
components/gfx/         硬件无关绘图库（画布、字形）及宿主单元测试
```

依赖方向：`main → bsp → esp_lcd + esp_driver_*`，`main → gfx`；`gfx` 不依赖 `bsp`，可脱离 ESP-IDF 在宿主机测试。`main` 只经 `bsp` 公开接口访问硬件。

## 二、构建

需要 ESP-IDF v6.x（实测基准 v6.1.1）；安装与激活见 [`../../docs/04-build-and-flash.md`](../../docs/04-build-and-flash.md)。以下命令在 `examples/demo/` 内执行：

```bash
scripts/build.sh          # 出厂配置：可选子系统全关
scripts/build.sh --all    # 全子系统配置：可选子系统全开
scripts/build.sh --mixed  # 混合配置：只开触摸与 MicroSD
```

三套配置使用独立构建目录（`build/`、`build-all/`、`build-mixed/`）与配置文件（`sdkconfig`、`sdkconfig.all`、`sdkconfig.mixed`），互不干扰。构建脚本默认 `IDF_PY_BUILD_JOBS=2`（可用环境变量覆盖）；直接调用 `idf.py` 时自行设置该变量。

三套配置的必要性：单配置会让关闭的子系统长期缺编译检查（`--all` 覆盖）；出厂与全开只覆盖门控两个角（`--mixed` 让 I2C 总线与 `status` 场景两个复合条件各由单侧满足）。Kconfig 只能门控本工程源码，第三方组件仍会获取、编译并作为链接输入，未引用段由 `--gc-sections` 丢弃；依赖声明见 `components/bsp/CMakeLists.txt` 注释。

## 三、烧录与操作

```bash
scripts/flash.sh --all          # 构建并烧录全子系统配置
scripts/flash.sh --mixed -p /dev/ttyACM0 -b 460800
```

`--all` / `--mixed` 可选，省略即默认配置；烧录参数由 `idf.py flash` 按所选配置生成。

默认端口 `/dev/ttyACM0`，对应 ESP32-S3 原生 USB-Serial-JTAG；该接口不会被 esptool 自动探测列出，须显式指定。串口权限（Arch 加入 `uucp` 组）见 [`../../docs/04-build-and-flash.md`](../../docs/04-build-and-flash.md) 第 7 节。

| 操作 | 作用 |
| --- | --- |
| 按 BOOT 键 | 切到下一场景 |
| 串口发 `n` / `p` | 下一场景 / 上一场景 |
| 串口发 `l` | 列出场景 |
| 串口发 `h` | 帮助 |

## 四、场景

| # | 名称 | 内容 | 需要外设 |
| --- | --- | --- | --- |
| 1 | `orient` | 四角方向标记与坐标轴，用于标定屏幕朝向 | 无 |
| 2 | `selftest` | 反色、色块、4 像素对齐、文本 | 无 |
| 3 | `solid` | 纯色循环，用于判断反色与字节序 | 无 |
| 4 | `pattern` | 彩带、16 级灰阶阶梯、4 像素条纹、像素棋盘 | 无 |
| 5 | `edge` | 6 条黑白硬边，区分推送接缝与面板串扰 | 无 |
| 6 | `text` | 文本渲染与 4 像素对齐的居中计算 | 无 |
| 7 | `scroll` | 每帧整屏重绘，用于评估带宽与流畅度 | 无 |
| 8 | `backlight` | 背光 5%–100% 往复 | 无 |
| 9 | `touch` | 触点位置与坐标，40 像素网格为参照 | 手指 |
| 10 | `rgb` | 红绿蓝白依次循环，屏上有同分量色块 | 无 |
| 11 | `audio` | 播放 C 大调音阶 | 喇叭 |
| 12 | `status` | 电池电压与 MicroSD 挂载情况 | 无 |

9 至 12 号场景随对应子系统开关参与编译：子系统关闭时场景不存在。场景通过 `enter` / `exit` 钩子管理硬件状态，离开时还原（`rgb` 熄灭灯珠、`backlight` 恢复满亮度、`audio` 静音），否则残留状态会一直生效并干扰后续场景判读。

## 五、可选子系统

仓库根 `components/bsp/Kconfig.projbuild` 中五个开关，默认全部关闭：

| 开关 | 子系统 | 关闭时 |
| --- | --- | --- |
| `BSP_ENABLE_TOUCH` | 触摸 | 不编译驱动与 `touch` 场景 |
| `BSP_ENABLE_RGB` | RGB 指示灯 | 不编译驱动与 `rgb` 场景 |
| `BSP_ENABLE_AUDIO` | 音频 | 不编译驱动与 `audio` 场景 |
| `BSP_ENABLE_BATTERY` | 电池检测 | 不编译驱动与 `status` 场景的电压部分 |
| `BSP_ENABLE_SDCARD` | MicroSD | 不编译驱动与 `status` 场景的存储部分 |

`status` 场景由 `main/Kconfig.projbuild` 的 `DEMO_ENABLE_STATUS_SCENE` 在电池检测或 MicroSD 任一启用时编译。

失败策略：必需子系统（显示、背光、按键）初始化失败即中止启动；启用触摸或音频时 I2C 总线也是必需项。可选子系统（触摸、RGB、音频、电池、MicroSD）失败仅告警降级，避免未插卡、未接喇叭等硬件缺省阻断整机启动。

I2C（IO38/IO39）由 `bsp_i2c` 唯一持有，触摸与音频编解码共用同一条总线；契约见 [`bsp_i2c.h`](../../components/bsp/include/bsp_i2c.h)。

## 六、宿主侧测试与门禁

宿主侧测试不需要硬件，也不需要 ESP-IDF 环境：

```bash
scripts/host-tests.sh
```

- `gfx` 单元测试：色彩与字节序、画布裁剪、跨行画布（stride）与越界、字形位序与放大、空指针防御。
- 场景渲染校验（`tools/preview`）：直接编译 `main/scenes/` 中 8 个硬件无关场景源码（与设备共用同一份文件），检查整屏覆盖、退出还原（`backlight`），对动画场景比较 0 帧与 1、13 帧；`pattern`、`edge`、`orient`、`text` 另有逐像素布局断言；输出字符图，可选 24 位 BMP（`preview <场景> <输出.bmp> [帧数]`）。

提交前门禁：

```bash
scripts/check.sh
```

依次运行宿主测试与三套配置构建；任一项失败即非零退出。

## 七、验证状态

| 子系统 | 状态 | 依据 |
| --- | --- | --- |
| 显示（QSPI 初始化、色彩、对齐） | 已实机验证 | 屏上可见；`selftest` / `pattern` 给出目视判据 |
| 背光通断 | 已实机验证 | 屏幕正常点亮 |
| 背光 PWM 调光 | 未验证 | 调光范围与低占空比下的闪烁未确认 |
| BOOT 按键 | 已实机验证 | 场景可切换 |
| 触摸 | 已实机验证 | 初始化成功，控制器报告最多 5 点；触点位置与坐标随手指变化 |
| RGB 指示灯 | 已实机验证 | 场景 10 颜色按序变化 |
| 音频 | 已实机验证 | 编解码在 I2C 0x18 应答；喇叭输出音阶 |
| 电池检测 | 部分验证 | ADC 与校准通路正常，可读出电压；无电池，未验证电量判据 |
| MicroSD | 未验证 | 无卡，挂载超时后按设计降级 |

未接入硬件的子系统仍会参与 `--all` 配置的编译，但其行为未在实机上确认。`--all` 配置下比出厂配置多出可选子系统的初始化耗时，屏初始化的验收判据以单独打印的「屏初始化耗时」一行为准，不含其余子系统。

## 八、规格书对应

本示例的引脚、时钟、初始化序列与判据与仓库根 `docs/` 下的规格书一致；以下映射是漂移检查点（规格书改而示例未同步时需要检查）：

| 规格书 | 工程实现 |
| --- | --- |
| `docs/01-hardware.md` | `components/bsp/Kconfig.projbuild` 引脚默认值、`components/bsp/src/bsp_touch.c` |
| `docs/02-electrical-and-timing.md` | `BSP_LCD_PIXEL_CLOCK_HZ`、`max_transfer_sz`、`components/bsp/src/bsp_backlight.c` |
| `docs/03-display-st77922.md` | `components/bsp/src/st77922_init_cmds.h`、`components/bsp/src/bsp_display.c`、`main/scenes/scene_text.c` 4 像素居中 |
| `docs/04-build-and-flash.md` | `scripts/build.sh`、`scripts/flash.sh` |
| `docs/05-runtime-and-resources.md` | `main/app.c`、门控子系统 |
| `docs/07-open-items.md` | 未验证项清单与验收判据 |

## 九、已知限制

- 面板对强对比水平边缘有轻微串扰；`edge` 场景用于区分面板串扰与推送接缝。
- 按键为电平轮询（约 20 ms 去抖）；音频场景每帧同步写 I2S 约 300 ms，该窗口内的按压会被漏掉。其余场景主循环周期约 10 ms。
- 其余未验证项与硬件限制见 [`../../docs/07-open-items.md`](../../docs/07-open-items.md)。
