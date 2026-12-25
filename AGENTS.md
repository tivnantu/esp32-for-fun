# esp32-for-fun 项目约定

LCDWiki ES3C35P（ESP32-S3，ST77922 QSPI）板级平台：`components/` 共享板级与绘图组件，`examples/<name>/` 示例工程，`docs/` 板级规格书。

先读 [`README.md`](README.md)、[`docs/README.md`](docs/README.md)；构建、烧录与规格书对应见 [`docs/04-build-and-flash.md`](docs/04-build-and-flash.md) 与 [`examples/demo/README.md`](examples/demo/README.md) 第八节；验证状态见示例 README 第七节，未验证项见 [`docs/07-open-items.md`](docs/07-open-items.md)。

## 验证

- 先按 `docs/04` 第 3 节激活 ESP-IDF v6.x（实测基准 v6.1.1，目标 esp32s3）。
- 代码改动的完成标准：`cd examples/demo && ./scripts/check.sh` 退出码 0（宿主测试 + 出厂/全开/混合三套构建）。脚本默认限并行；直接运行 `idf.py` 时设 `IDF_PY_BUILD_JOBS=2`（8 GB 机器按默认并行会拖死系统）。
- `examples/demo` 的门禁只覆盖 demo；改动 `components/` 后跑所有受影响示例的门禁。新示例提供自己的 `scripts/check.sh`（参照 demo 改工程名与场景清单：`main/CMakeLists.txt`、`tools/preview/CMakeLists.txt`、`scripts/host-tests.sh`、`scripts/flash.sh`）。
- 自动门禁不含实机验证。烧录前确认端口/设备；实测后同步 `docs/07-open-items.md` 第 1 节与示例 README 第七节验证状态。
- 纯文档改动：检查相对链接可达；跑 `npx --yes markdownlint-cli2 "**/*.md"`（配置见 `.markdownlint-cli2.yaml`）；`git add` 后跑 `git diff --cached --check`，不跑 ESP-IDF 构建。

## 目录与组件约定

- 新示例以 `examples/demo/` 为模板：`CMakeLists.txt`（`EXTRA_COMPONENT_DIRS` 指向 `../../components`，置于 `include(...project.cmake)` 之前）、`sdkconfig.defaults`、`README.md`、`scripts/`；有多套配置时再加 `configs/`。结构见示例 README 第一节与 `docs/04` 第 4 节。
- 可选子系统由 `components/bsp/Kconfig.projbuild` 的 `BSP_ENABLE_*` 门控、默认关闭；在示例 `sdkconfig.defaults` 显式打开。引脚/时钟只在 Kconfig 改。
- `components/bsp/CMakeLists.txt` 的 `REQUIRES`/`PRIV_REQUIRES` 精确列实际依赖，不按 Kconfig 条件化，不写 `driver` 伞组件；复合门控复用派生符号（如 `BSP_ENABLE_I2C_BUS`），示例专属门控放 `main/Kconfig.projbuild`。I2C 总线由 `bsp_i2c` 独占；`main` 只经 `bsp` 公开接口访问硬件。
- 改 bsp 公开头/接口时同步 `examples/demo/tools/preview/stubs/`；宿主侧按 `-Wall -Wextra -Werror` 编译。
- 生成物清单以 `.gitignore` 为准（`build*/`、`managed_components/`、生成的 `sdkconfig` 等）；配置源是 `sdkconfig.defaults` / `configs/`；`dependencies.lock` 纳入版本控制。新增构建目录或 `sdkconfig.<变体>` 时同步 `.gitignore`。
- 新增或修改的 C 代码按 `.clang-format` 格式化（`clang-format -i <files>`），注释用中文；`font8x8_basic.h` 等 vendored 文件保持原样；新文件不加版权/SPDX 头，沿用现状。

## 文档与提交

- 文档改动时同步相关交叉引用与示例 README 的规格书对应关系。
- 提交消息用 Conventional Commits + 中文摘要（如 `docs: ...`、`fix: ...`）；只暂存本任务涉及文件，不扫入工作区在途改动。`main` 直接提交。

## 许可

仓库自身代码与文档采用 MIT 许可（`LICENSE`）；第三方组件与厂商资料见 `NOTICE`。
