# esp32-for-fun

LCDWiki ES3C35P（ESP32-S3，ST77922 QSPI，320×480）板级实验仓库：共享板级与绘图组件、ESP-IDF 示例工程与板级规格书。

## 布局

| 路径 | 内容 |
| --- | --- |
| `components/` | 跨示例共享组件：`bsp`（板级驱动）、`gfx`（硬件无关绘图库与宿主测试） |
| `examples/` | 示例工程，当前 [`examples/demo/`](examples/demo/README.md)（完整演示：三套配置、宿主测试、场景） |
| `docs/` | ES3C35P 规格书与实测记录，入口 [`docs/README.md`](docs/README.md) |
| `AGENTS.md` | AI 与自动化协作者约定（命令、门禁、目录、提交） |

## 快速开始

需要 ESP-IDF v6.x（实测基准 v6.1.1）；安装与激活见
[`docs/04-build-and-flash.md`](docs/04-build-and-flash.md)。激活后在示例目录验证：

```bash
cd examples/demo
./scripts/check.sh
```

示例的构建、烧录、场景与验证命令见 [`examples/demo/README.md`](examples/demo/README.md)。新增示例放 `examples/<name>/`，共享代码放 `components/`；约定见 [`AGENTS.md`](AGENTS.md)。

## 许可

仓库自身代码与文档采用 MIT 许可，见 [`LICENSE`](LICENSE)；第三方组件与厂商资料的声明见 [`NOTICE`](NOTICE)。
