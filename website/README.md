# EUI 网页文档

本站使用 VitePress，中文为默认语言，英文页面位于 `/en/`。网页相关配置、主题和构建脚本集中在本目录；Qt 项目的构建不依赖 Node.js。

## 本地运行

安装 Node.js 22 或更新的 LTS 版本，在本目录运行：

```powershell
npm ci
npm run dev
```

打开终端输出的地址，默认是 `http://127.0.0.1:5173/EUI/`。

```powershell
npm run check
npm run build
npm run preview
```

`check` 检查中英文页面、内部链接及锚点、截图语言、组件示例、属性覆盖和关键方法。`build` 生成静态网站，输出到 `.vitepress/dist/`；`preview` 预览构建结果，默认地址为 `http://127.0.0.1:4173/EUI/`。

## 内容来源

| 内容 | 维护位置 |
| --- | --- |
| 首页布局与样式 | `.vitepress/theme/` |
| 快速开始与内容转换 | `scripts/generate.mjs` |
| 三版新增组件指南、组件使用说明与当前限制 | `content/development.json` 和 `scripts/generate.mjs` |
| 三版新功能截图 | `content/previews/{cpp,python,qtwidgets}/`，使用对应版本 Gallery 的真实画面 |
| 三个版本已发布的二进制版本号 | `content/releases.json` |
| 版本对比、分平台下载地址与 Python 安装示例中的 wheel 文件名 | `scripts/generate.mjs` |
| Qt Widgets 版本、指南、C++ 类声明位置与更新记录 | `content/qtwidgets/`，从 `source.json` 指定的提交同步 |
| Python 发行版本号、指南与更新记录 | `content/pyside6/`，来源提交记录在 `source.json` |
| 构建、接入、功能、Gallery 及常见问题 | `../docs/guide.zh-CN.md`、`../docs/guide.en.md` |
| 组件分类、名称、示例入口与引入版本 | `../example/src/ExampleCatalog.cpp` |
| 属性类型、默认值与中英文说明 | `../example/data/component-api.json` |
| 组件示例 | Gallery 页面、`*Showcase.qml`、高级表格与头像示例、`DesktopExamples.qml`、`ExampleData.cpp`、`PrimeSamples.js`、`AntDesignSamples.js` 和图表选项 |
| 浏览器适配 | `playground/examples.mjs` 处理预览容器、头像数据、图标搜索、实时图表及桌面运行说明 |
| 信号和方法签名 | 组件 QML 源码及原生类的 `Q_INVOKABLE` 声明 |
| 信号、方法的中英文用途说明 | `scripts/interface-descriptions.mjs` |
| 截图、更新记录和标志 | `../docs/screenshots/`、`../CHANGELOG.md`、`../assets/eui-mark.svg` |

`dev`、`check` 和 `build` 会先生成 `.generated/`。修改内容来源后重新运行命令即可更新生成页面。开发服务器运行期间修改上游文档或 API 数据后，重新启动 `npm run dev`。

## 新增组件与示例

访问 `/guide/development` 可查看当前版本的新增组件、增强功能、示例和限制。页面顶部可切换三种实现，英文使用 `/en/` 前缀。Qt Quick 和 PySide6 共用 QML 详情，Qt Widgets 详情显示可复制的 C++ 函数和公开声明。打开组织图页面后，拖动节点宽度滑块可以检查极窄节点上的文字省略与恢复。

新增或增强组件时，先更新 Gallery、双语标题和接口说明，再更新 `content/development.json` 中对应的 `zh` 和 `en` 文本。下一节介绍如何从本地 Widgets 源码提取示例。截图按 `组件名-zh.png`、`组件名-dark-zh.png`、`组件名-en.png` 和 `组件名-dark-en.png` 命名。总览使用 `cpp/overview` 前缀。请保留发行版的截图索引、下载版本和源码快照。

`npm run check` 会校验新增组件指南与组件目录、详情、截图、版本切换和更新记录之间的对应关系。改动 QML 组件或注册代码后，重新构建浏览器运行文件，再检查中英文在线示例。网页上的组织图滑块是额外的交互示例，不计入桌面 Gallery 总数。

## 三种实现

| 实现 | 指南 | 组件目录 | 更新记录 | 下载页锚点 |
| --- | --- | --- | --- | --- |
| C++ / Qt Quick | `/guide/` | `/components/` | `/changelog` | `#cpp` |
| Python / PySide6 | `/pyside6/guide/` | `/components/` | `/pyside6/changelog` | `#python` |
| C++ / Qt Widgets | `/qtwidgets/guide/` | `/qtwidgets/components/` | `/qtwidgets/changelog` | `#qtwidgets` |

英文路径统一增加 `/en`。三套指南都包含快速开始和六个章节。切换实现时保留语言与章节。顶栏根据当前实现链接到对应的指南、组件、更新记录和下载卡片。在线体验仅运行 Qt Quick 和 PySide6 共用的 QML 示例。

Python 和 Qt Widgets 均使用已提交的文档快照，网站构建无需访问相邻仓库。同步 Python 版时，从同一提交提取 `docs/guide.zh-CN.md`、`docs/guide.en.md` 和 `CHANGELOG.md` 到 `content/pyside6/`，并更新 `source.json` 的版本号与提交。Qt Quick 和 PySide6 的明暗主题截图共用 `../docs/screenshots/1.4.1/`，同步时需核对引用图片。

同步 Qt Widgets 版时，先更新 `content/qtwidgets/source.json` 中的版本号和完整提交号，再在 `website/` 下执行以下命令。最后一个参数是本机的 Qt Widgets 仓库路径。

```powershell
node scripts/sync-qtwidgets.mjs ../../EUI-QtWidgets
npm run check
```

脚本用 `git show` 读取指定提交的中英文指南、更新记录、公开组件清单和头文件，生成 `components.json` 中的声明位置。指南中图片预览和源码面板的中英文、明暗主题截图同步到 `content/qtwidgets/screenshots/`，与 Qt Quick 截图分开存放。原生目录共用 Gallery 的分类和中英文名称。提供 C++ 示例的组件在详情页链接到头文件，其他组件从目录直接链接到对应提交的声明行。

新增组件和增强功能单独保存 C++ 示例与公开声明。确认相邻仓库的 Gallery 内容后，在 `website/` 下运行 `node scripts/sync-qtwidgets.mjs ../../EUI-QtWidgets --development`，从工作区的 `ExampleWorkbench.cpp` 和 `catalog.json` 生成 `content/qtwidgets/development.json`。该命令保留已发布版本的源码链接、下载和版本信息。组件目录按各版的当前版本与 `introducedIn` 显示新增标记。新增组件与示例专题使用 `scripts/generate.mjs` 中的 `highlightsVersion`，仅在更新专题内容时同步修改。构建站点无需访问相邻仓库。

Qt Widgets 卡片提供该提交的源码 ZIP 和正式发行版下载。Widgets 的 Windows 包使用 `-qt5`，macOS 包使用 `-qt6`，文件名与内置更新器保持一致。

下载版本与源码、指南版本可以不同。更新 `content/releases.json` 前，核对 [Qt Quick 发行页](https://github.com/lihechuan/EUI/releases)、[PySide6 发行页](https://github.com/lihechuan/EUI-PySide6/releases) 和 [Qt Widgets 发行页](https://github.com/lihechuan/EUI-QtWidgets/releases) 的公开附件。生成器使用对应的发行版本号生成下载链接和 Python 安装命令，保留原始指南快照。平台、架构或命名变化时，一并更新 `scripts/generate.mjs` 中的下载列表和 `scripts/check.mjs` 的校验。

## 浏览器检查

每个组件的中英文示例数应一致，每页至少 5 例，标题和源码在页内唯一。`check-component-examples.py` 在浏览器中分别执行中文浅色和英文深色示例。`EFilePicker`、`EFolderPicker`、`EUpload`、`EMediaPlayer`、`EECharts`、`EFileExplorer`、`EPdfViewer` 和 `ESystemTrayIcon` 留在桌面运行。网页表格不使用桌面 `layoutKey`，头像取自运行器打包的 `assets/images/gallery`。

生产预览启动后，可运行以下检查。需要安装 Python Playwright、Chromium 和 Pillow，也可通过 `CHROMIUM_EXECUTABLE` 指定浏览器。各脚本接受可选的预览地址参数，默认访问 `http://127.0.0.1:4173/EUI/`。

```powershell
python scripts/smoke.py
python scripts/check-editions.py
python scripts/check-navigation.py
python scripts/check-screenshot-theme.py
python scripts/check-editor.py
python scripts/check-playground.py
python scripts/check-component-examples.py
```
