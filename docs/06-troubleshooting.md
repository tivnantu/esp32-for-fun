# 故障定位

按症状检索；根因与处置在对应章节。

| 症状 | 首要怀疑 | 详见 |
| --- | --- | --- |
| 背光亮，屏幕无任何内容 | 初始化序列与本模块不匹配 | [`03-display-st77922.md`](03-display-st77922.md) 第 4 节 |
| 背光不亮，屏幕全黑 | 背光 IO41 未拉高；供电异常；排线 | [`02-electrical-and-timing.md`](02-electrical-and-timing.md) 第 7 节、[`03-display-st77922.md`](03-display-st77922.md) 第 2 节 |
| 颜色偏移，深色发紫或发红 | RGB565 字节序未交换 | [`03-display-st77922.md`](03-display-st77922.md) 第 6 节 |
| 黑白颠倒，整体反色 | 未下发 `INVON` | [`03-display-st77922.md`](03-display-st77922.md) 第 4 节 |
| 局部刷新花屏、列错位 | 列地址未按 4 像素对齐 | [`03-display-st77922.md`](03-display-st77922.md) 第 7 节 |
| 烧录失败 | 未进入下载模式；串口被占用；权限 | [`04-build-and-flash.md`](04-build-and-flash.md) 第 6–9 节 |
| 串口无日志 | 控制台未切至对应接口；权限不足 | [`04-build-and-flash.md`](04-build-and-flash.md) 第 7、9 节 |
| 切换场景后仍有声音或灯亮 | 场景 `exit` 未还原该项硬件状态 | [`examples/demo/README.md`](../examples/demo/README.md) 第四、五节 |
| 关闭再打开编解码时出现 I2S 通道错误 | 停止输出误用了关闭流程 | [`bsp_audio.h`](../components/bsp/include/bsp_audio.h) |

## 不可作为判据的现象

- `esp_lcd_*` 全部返回 `ESP_OK`：面板未显示或初始化异常时调用同样返回成功。
- 出现 `The 3Ah command has been used and will be overwritten` 等警告：初始化序列覆盖驱动内置值时的预期输出。
- 背光点亮：只说明 IO41 与背光电路正常，与面板数据通路无关。

音频停止与场景还原契约见 [`bsp_audio.h`](../components/bsp/include/bsp_audio.h)。
