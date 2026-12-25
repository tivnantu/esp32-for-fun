/*
 * 显示接口。
 *
 * 调用方不接触 ST77922 的任何细节：QSPI 命令编码、初始化序列、字节序、
 * 4 像素对齐均由本组件内部处理。
 *
 * 像素格式为面板序 RGB565，由 gfx_panel_color() 生成（见 gfx 组件）。
 */

#pragma once

#include "esp_err.h"

#include <stdint.h>

/* 面板几何（像素）。编译期常量，可用于静态缓冲区尺寸。 */
#define BSP_DISPLAY_WIDTH  320
#define BSP_DISPLAY_HEIGHT 480

/*
 * 初始化 QSPI 总线、面板 IO 与 ST77922 驱动。
 * 不点亮背光 —— 背光由 bsp_backlight_* 独立控制。
 */
esp_err_t bsp_display_init(void);

/*
 * 将面板序像素推送到指定矩形。
 *
 * 矩形须位于面板内，且 x 与 x + w 均为 4 的倍数（ST77922 双栅极要求，
 * 见规格书第 7 节）。不满足时返回 ESP_ERR_INVALID_ARG。
 */
esp_err_t bsp_display_flush(int x, int y, int w, int h, const uint16_t *pixels);
