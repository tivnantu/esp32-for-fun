# ES3C35P 开发规格书

LCDWiki ES3C35P（ESP32-S3，ST77922 QSPI，320×480）的规格与实测记录。

## 适用硬件

| 项 | 值 |
| --- | --- |
| SKU | ES3C35P（带喇叭）/ ES3C35P-NS（无喇叭） |
| 模组 | ESP32-S3R8，16 MB 外接 QSPI Flash + 8 MB 封装内 OPI PSRAM |
| 屏 | 3.5" IPS，320×480，ST77922，QSPI，电容触摸 |
| 制造方 | 深圳市全动电子技术有限公司（QDtech） |

同源硬件：QDtech 的 ESP32-S3 3.5 英寸板与本模块引脚、初始化序列完全一致。

## 文档

| 文件 | 内容 |
| --- | --- |
| [`01-hardware.md`](01-hardware.md) | 器件型号、引脚分配与复用、启动配置引脚、电源、机械、引脚勘误 |
| [`02-electrical-and-timing.md`](02-electrical-and-timing.md) | 时钟与带宽、时间指标、上电与复位、电流热、背光 |
| [`03-display-st77922.md`](03-display-st77922.md) | QSPI 协议、初始化序列、必需配置、字节序、4 像素对齐、横屏 |
| [`04-build-and-flash.md`](04-build-and-flash.md) | ESP-IDF 基准、安装与激活、编译、烧录、串口、环境排障 |
| [`05-runtime-and-resources.md`](05-runtime-and-resources.md) | 运行时模型、低功耗、Flash 分区、内存预算 |
| [`06-troubleshooting.md`](06-troubleshooting.md) | 症状索引与处置入口 |
| [`07-open-items.md`](07-open-items.md) | 未验证项登记、批次风险、验收判据 |

## 厂商资料

厂商为深圳市全动电子技术有限公司（QDtech），资料由 LCDWiki 发布：

- 产品页：[中文](https://www.lcdwiki.com/zh/index.php?title=3.5inch_ESP32-S3_Display) / [English](https://www.lcdwiki.com/3.5inch_ESP32-S3_Display)
- 在线资料目录：<https://www.lcdwiki.com/res/ES3C35P/>
- 产品规格书：[中文 V1.0](https://www.lcdwiki.com/res/ES3C35P/3.5inch_IPS_ESP32-S3%E4%BA%A7%E5%93%81%E8%A7%84%E6%A0%BC%E4%B9%A6_V1.0.pdf) / [English V1.0](https://www.lcdwiki.com/res/ES3C35P/3.5inch_IPS_ESP32-S3_Specification_V1.0.pdf)
- 用户手册：[中文](https://www.lcdwiki.com/res/ES3C35P/3.5inch_IPS_ESP32-S3%E7%94%A8%E6%88%B7%E6%89%8B%E5%86%8C.pdf) / [English](https://www.lcdwiki.com/res/ES3C35P/3.5inch_IPS_ESP32-S3_User_Manual.pdf)
- 快速使用说明：[中文](https://www.lcdwiki.com/res/ES3C35P/3.5inch_ESP32-S3_%e5%bf%ab%e9%80%9f%e4%bd%bf%e7%94%a8%e6%89%8b%e5%86%8c.pdf) / [English](https://www.lcdwiki.com/res/ES3C35P/3.5inch_ESP32-S3_Quick_Start_Manual.pdf) / [快速使用资料包](https://www.lcdwiki.com/res/ES3C35P/3.5inch_IPS_ESP32-S3_ES3C35P_Quick_Start.zip)
- 原理图：[ESP32-S3原理图.pdf](https://www.lcdwiki.com/res/ES3C35P/ESP32-S3%E5%8E%9F%E7%90%86%E5%9B%BE.pdf)
- 尺寸图：[3.5inch_ESP32-S3_touch_Size.pdf](https://www.lcdwiki.com/res/ES3C35P/3.5inch_ESP32-S3_touch_Size.pdf)
- 3D 图：[3.5inch_ESP32-S3_board.zip](https://www.lcdwiki.com/res/ES3C35P/3.5inch_ESP32-S3_board.zip)
- IO 资源分配表：[ESP32-S3_IO资源分配表.xlsx](https://www.lcdwiki.com/res/ES3C35P/ESP32-S3_IO%E8%B5%84%E6%BA%90%E5%88%86%E9%85%8D%E8%A1%A8.xlsx)
- 完整资料包：从产品页「完整资料包下载」获取（百度网盘、123 云盘），含 `1-示例程序_Demo/`、`3-尺寸图/`、`4-数据手册_DataSheet/`、`5-原理图_Schematic/` 等目录

文中 `1-示例程序_Demo/`、`3-尺寸图/`、`4-数据手册_DataSheet/`、`5-原理图_Schematic/` 与 `Example_*` 均指随板厂商资料包（本仓库未收录）。

标记约定：`[实测+交叉]` 本模块实测且与厂商资料一致；`[实测]` 本模块实测；`[文档]` 厂商资料记载、未实测；`[勘误]` 厂商资料错误，附正确值。

术语：

- **基准实现**：CPU 160 MHz、无 GUI 框架、全部可选子系统关闭的构建；组件版本取下方实测基准。验收界值与 `max_transfer_sz` 以它为准。
- **实测基准**：实测所用的具体补丁版本。ESP-IDF 以 v6.x 大版本为基线，同大版本其他补丁版本预期兼容，未逐版实测。

## 实测基准

| 组件 | 版本 |
| --- | --- |
| ESP-IDF | 6.1.1 |
| espressif/esp_lcd_st77922 | 2.0.2 |
| espressif/esp_codec_dev | 1.6.2 |
| espressif/led_strip | 3.0.3 |
| espressif/cmake_utilities | 0.5.3 |

厂商验证组合（见厂商工程 `1-示例程序_Demo/ESP-IDF/3.5inch_ESP32-S3_LVGL/dependencies.lock`）：ESP-IDF 5.4.2 + `esp_lcd_st77922` 1.0.3 + LVGL 8.4.0。`esp_lcd_st77922` 的 IDF 要求随版本变化：1.0.3 为 `>5.0.4,!=5.1.1`，2.0.2 为 `>=5.4`。

## 覆盖边界

各子系统实测状态见 [`examples/demo/README.md`](../examples/demo/README.md) 第七节；未验证项与验收判据见 [`07-open-items.md`](07-open-items.md)。
